import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/game_engine.dart';
import '../core/statistics.dart';
import '../core/theme.dart';
import '../core/word_list.dart';
import '../main.dart';
import '../widgets/board_widget.dart';
import '../widgets/completion_modal.dart';
import '../widgets/help_modal.dart';
import '../widgets/keyboard_widget.dart';
import '../widgets/settings_modal.dart';
import '../widgets/statistics_modal.dart';

import '../core/models/game_config.dart';

class GameScreen extends StatefulWidget {
  final GameConfig config;

  const GameScreen({super.key, required this.config});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameStatistics _stats;
  bool _isLoading = true;
  bool _isCheckingWord = false;
  String _dailyWord = '';

  String _currentGuess = '';
  List<String> _guesses = [];

  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _initGame() async {
    await WordList.load(widget.config);
    _dailyWord = WordList.getDailyWord(DateTime.now(), widget.config);
    _stats = await GameStatistics.load(widget.config.statisticsKey, widget.config.maxGuesses);

    if (widget.config.isDaily) {
      final today = DateTime.now().toIso8601String().split('T')[0];
      _stats.resetDailyStateIfNewDay(today);
    } else {
      // For practice mode, don't restore old guesses to allow endless play
      _stats.currentGuesses = [];
      _stats.isGameWon = false;
      _stats.isGameLost = false;
    }

    setState(() {
      _guesses = List<String>.from(_stats.currentGuesses);
      _isLoading = false;
    });
  }

  void _onKeyPressed(String key) {
    if (_stats.isGameWon || _stats.isGameLost) return;
    if (_currentGuess.length < widget.config.wordLength) {
      setState(() {
        _currentGuess += key;
      });
    }
  }

  void _onBackspacePressed() {
    if (_stats.isGameWon || _stats.isGameLost) return;
    if (_currentGuess.isNotEmpty) {
      setState(() {
        _currentGuess = _currentGuess.substring(0, _currentGuess.length - 1);
      });
    }
  }

  int? _invalidRowIndex;

  Future<void> _onEnterPressed() async {
    if (_stats.isGameWon || _stats.isGameLost || _isCheckingWord) return;
    if (_currentGuess.length < widget.config.wordLength) {
      setState(() {
        _invalidRowIndex = _guesses.length;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _invalidRowIndex = null);
      });
      _showToast('Not enough letters');
      return;
    }

    setState(() {
      _isCheckingWord = true;
    });

    final isValid = await WordList.isValidWord(_currentGuess);

    if (!mounted) return;

    setState(() {
      _isCheckingWord = false;
    });

    if (!isValid) {
      setState(() {
        _invalidRowIndex = _guesses.length;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _invalidRowIndex = null);
      });
      _showToast('Not in word list');
      return;
    }

    setState(() {
      _guesses.add(_currentGuess);
      _stats.currentGuesses = List<String>.from(_guesses);

      if (_currentGuess == _dailyWord) {
        if (widget.config.isDaily) {
          _stats.recordWin(_guesses.length);
        } else {
          _stats.isGameWon = true; // Just set state for UI
        }
        final messages = ['Genius!', 'Magnificent!', 'Impressive!', 'Splendid!', 'Great!', 'Phew!', 'Nice!', 'Good!'];
        _showToast(messages[(_guesses.length - 1) % messages.length], duration: const Duration(seconds: 2));
        Future.delayed(const Duration(milliseconds: 2500), () {
          if (mounted) CompletionModal.show(context, _stats, widget.config);
        });
      } else if (_guesses.length >= widget.config.maxGuesses) {
        if (widget.config.isDaily) {
          _stats.recordLoss();
        } else {
          _stats.isGameLost = true; // Just set state for UI
        }
        _showToast(_dailyWord, duration: const Duration(seconds: 3));
        Future.delayed(const Duration(milliseconds: 3200), () {
          if (mounted) CompletionModal.show(context, _stats, widget.config);
        });
      } else {
        if (widget.config.isDaily) _stats.save();
      }

      _currentGuess = '';
    });
  }

  void _handlePhysicalKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.enter) {
      _onEnterPressed();
    } else if (key == LogicalKeyboardKey.backspace) {
      _onBackspacePressed();
    } else {
      final label = event.logicalKey.keyLabel;
      if (label.length == 1 && RegExp(r'[A-Za-z]').hasMatch(label)) {
        _onKeyPressed(label.toUpperCase());
      }
    }
  }

  void _showToast(String message, {Duration duration = const Duration(seconds: 1)}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Map<String, LetterState> _getKeyboardStates() {
    Map<String, LetterState> states = {};
    for (String guess in _guesses) {
      List<LetterState> rowEval = GameEngine.evaluateGuess(guess, _dailyWord);
      for (int i = 0; i < widget.config.wordLength; i++) {
        String letter = guess[i];
        LetterState current = states[letter] ?? LetterState.empty;
        LetterState evaluated = rowEval[i];
        if (evaluated == LetterState.correct) {
          states[letter] = LetterState.correct;
        } else if (evaluated == LetterState.present && current != LetterState.correct) {
          states[letter] = LetterState.present;
        } else if (evaluated == LetterState.absent && current == LetterState.empty) {
          states[letter] = LetterState.absent;
        }
      }
    }
    return states;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handlePhysicalKeyEvent,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          // Emulate radial gradients from the web
          gradient: RadialGradient(
            center: const Alignment(-0.6, -1.0),
            radius: 1.5,
            colors: [
              primaryColor.withValues(alpha: 0.14),
              bgColor,
            ],
            stops: const [0.0, 1.0],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => HelpModal.show(context, widget.config),
          ),
          title: Text(
            widget.config.title,
            style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.bar_chart),
              onPressed: () => StatisticsModal.show(context, _stats),
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => SettingsModal.show(
                context,
                currentTheme: GuesslyApp.of(context).themeMode,
                onThemeChanged: (mode) => GuesslyApp.of(context).setThemeMode(mode),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              BoardWidget(
                guesses: _guesses,
                currentGuess: _currentGuess,
                answer: _dailyWord,
                config: widget.config,
                invalidRowIndex: _invalidRowIndex,
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: KeyboardWidget(
                  onKeyPressed: _onKeyPressed,
                  onBackspacePressed: _onBackspacePressed,
                  onEnterPressed: _onEnterPressed,
                  letterStates: _getKeyboardStates(),
                  isChecking: _isCheckingWord,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
