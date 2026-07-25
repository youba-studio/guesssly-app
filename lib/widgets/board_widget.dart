import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/game_engine.dart';
import '../core/theme.dart';
import '../core/models/game_config.dart';

class BoardWidget extends StatelessWidget {
  final List<String> guesses;
  final String currentGuess;
  final String answer;
  final GameConfig config;
  final int? invalidRowIndex;

  const BoardWidget({
    super.key,
    required this.guesses,
    required this.currentGuess,
    required this.answer,
    required this.config,
    this.invalidRowIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(config.maxGuesses, (rowIndex) {
        String word = '';
        bool isSubmittedRow = false;

        if (rowIndex < guesses.length) {
          word = guesses[rowIndex];
          isSubmittedRow = true;
        } else if (rowIndex == guesses.length) {
          word = currentGuess;
        }

        word = word.padRight(config.wordLength, ' ');

        Widget row = Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(config.wordLength, (colIndex) {
            String letter = word[colIndex];
            LetterState state = LetterState.tbd;

            if (isSubmittedRow) {
              final evaluation = GameEngine.evaluateGuess(guesses[rowIndex], answer);
              state = evaluation[colIndex];
            } else if (letter != ' ') {
              state = LetterState.empty;
            }

            return TileWidget(
              letter: letter,
              state: state,
              delay: isSubmittedRow ? colIndex * 300 : 0,
            );
          }),
        );

        if (invalidRowIndex == rowIndex) {
          row = row.animate().shake(hz: 8, offset: const Offset(8, 0), duration: 400.ms);
        }

        return row;
      }),
    );
  }
}

class TileWidget extends StatelessWidget {
  final String letter;
  final LetterState state;
  final int delay;

  const TileWidget({
    super.key,
    required this.letter,
    required this.state,
    this.delay = 0,
  });

  Color _getBackgroundColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    switch (state) {
      case LetterState.correct:
        return AppColors.success(isDark);
      case LetterState.present:
        return AppColors.present(isDark);
      case LetterState.absent:
        return AppColors.absent(isDark);
      case LetterState.tbd:
      case LetterState.empty:
        return Colors.transparent;
    }
  }

  Color _getBorderColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (state == LetterState.tbd || state == LetterState.empty) {
      return letter != ' ' 
        ? (isDark ? AppColors.darkBorder : AppColors.lightBorder)
        : (isDark ? Colors.grey.shade800 : Colors.grey.shade300);
    }
    return Colors.transparent;
  }

  Color _getTextColor(BuildContext context) {
    if (state == LetterState.tbd || state == LetterState.empty) {
      return Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    // Dynamic tile width/height based on parent constraints or just slightly smaller
    // to accommodate 8 rows and potentially 5 columns cleanly
    double size = 58; 
    
    Widget tile = Container(
      width: size,
      height: size,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        border: Border.all(color: _getBorderColor(context), width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: Text(
        letter.trim(),
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: _getTextColor(context),
        ),
      ),
    );

    if (state != LetterState.tbd && state != LetterState.empty) {
      tile = tile.animate(delay: delay.ms).flipV(duration: 400.ms);
    } else if (letter != ' ') {
      tile = tile.animate().scale(begin: const Offset(0.8, 0.8), duration: 100.ms);
    }

    return tile;
  }
}
