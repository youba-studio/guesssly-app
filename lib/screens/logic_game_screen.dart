import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/statistics.dart';
import '../core/theme.dart';
import '../core/word_list.dart';
import '../main.dart';
import '../widgets/logic_board_widget.dart';
import '../widgets/logic_completion_modal.dart';
import '../widgets/logic_help_modal.dart';
import '../widgets/keyboard_widget.dart';
import '../widgets/settings_modal.dart';
import '../widgets/statistics_modal.dart';

import '../core/models/game_config.dart';

class LogicGameScreen extends StatefulWidget {
  final GameConfig config;

  const LogicGameScreen({super.key, required this.config});

  @override
  State<LogicGameScreen> createState() => _LogicGameScreenState();
}

class _LogicGameScreenState extends State<LogicGameScreen> {
  late GameStatistics _stats;
  bool _isLoading = true;
  bool _isCheckingWord = false;
  String _dailyWord = '';

  String _currentGuess = '';
  List<String> _guesses = [];

  final FocusNode _focusNode = FocusNode();
  
  // Logic specific
  DateTime? _gameStartTime;
  Duration _elapsedTime = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _timer?.cancel();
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

    if (!_stats.isGameWon && !_stats.isGameLost) {
      _gameStartTime = DateTime.now();
      _startTimer();
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      
      final now = DateTime.now();
      
      // Check for midnight reset if this is a daily game
      if (widget.config.isDaily) {
        final lastPlayedDay = _stats.lastPlayedDate;
        final today = now.toIso8601String().split('T')[0];
        if (lastPlayedDay.isNotEmpty && lastPlayedDay != today) {
          // Midnight passed! Reset the game automatically
          _initGame();
          return;
        }
      }

      if (!_stats.isGameWon && !_stats.isGameLost && _gameStartTime != null) {
        setState(() {
          _elapsedTime = now.difference(_gameStartTime!);
        });
      }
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

      bool gameEnded = false;

      if (_currentGuess == _dailyWord) {
        if (widget.config.isDaily) {
          _stats.recordWin(_guesses.length);
        } else {
          _stats.isGameWon = true;
        }
        gameEnded = true;
      } else if (_guesses.length >= widget.config.maxGuesses) {
        if (widget.config.isDaily) {
          _stats.recordLoss();
        } else {
          _stats.isGameLost = true;
        }
        gameEnded = true;
      } else {
        if (widget.config.isDaily) _stats.save();
      }

      if (gameEnded) {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) LogicCompletionModal.show(context, _stats, widget.config, _dailyWord, _elapsedTime);
        });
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    bool isGameOver = _stats.isGameWon || _stats.isGameLost;

    return KeyboardListener(
      focusNode: _focusNode,
      autofocus: true,
      onKeyEvent: _handlePhysicalKeyEvent,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () => LogicHelpModal.show(context, widget.config),
          ),
          title: Text(
            widget.config.title,
            style: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 1.2),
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
              const SizedBox(height: 16),
              LogicBoardWidget(
                guesses: _guesses,
                currentGuess: _currentGuess,
                answer: _dailyWord,
                config: widget.config,
                invalidRowIndex: _invalidRowIndex,
              ),
              const Spacer(),
              
              if (isGameOver)
                // Persistent Answer Reveal
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ]
                  ),
                  child: Column(
                    children: [
                      Text(
                        "Today's Word",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkSecondaryText : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dailyWord,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 6,
                          color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // Keyboard
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: KeyboardWidget(
                    onKeyPressed: _onKeyPressed,
                    onBackspacePressed: _onBackspacePressed,
                    onEnterPressed: _onEnterPressed,
                    letterStates: const {}, // Always neutral
                    isChecking: _isCheckingWord,
                  ),
                ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

