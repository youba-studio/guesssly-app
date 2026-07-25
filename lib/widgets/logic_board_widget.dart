import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/game_engine.dart';
import '../core/theme.dart';
import '../core/models/game_config.dart';

class LogicBoardWidget extends StatelessWidget {
  final List<String> guesses;
  final String currentGuess;
  final String answer;
  final GameConfig config;
  final int? invalidRowIndex;

  const LogicBoardWidget({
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

        // Evaluate logic feedback for submitted rows
        ({int greenCount, int yellowCount})? feedback;
        if (isSubmittedRow) {
          feedback = GameEngine.evaluateLogic(guesses[rowIndex], answer);
        }

        Widget row = Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The tiles — always neutral colored
              ...List.generate(config.wordLength, (colIndex) {
                String letter = word[colIndex];
                bool hasLetter = letter != ' ';
                bool isActiveRow = rowIndex == guesses.length;

                return _LogicTile(
                  letter: letter,
                  isSubmitted: isSubmittedRow,
                  hasLetter: hasLetter,
                  delay: isSubmittedRow ? colIndex * 100 : 0,
                  isActiveRow: isActiveRow,
                );
              }),

              // Feedback indicators beside the row
              const SizedBox(width: 12),
              SizedBox(
                width: 72,
                child: isSubmittedRow && feedback != null
                    ? Row(
                        children: [
                          _FeedbackBadge(
                            count: feedback.greenCount,
                            activeColor: AppColors.lightSuccess,
                            delay: config.wordLength * 100 + 200,
                          ),
                          const SizedBox(width: 6),
                          _FeedbackBadge(
                            count: feedback.yellowCount,
                            activeColor: AppColors.lightPresent,
                            delay: config.wordLength * 100 + 400,
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );

        if (invalidRowIndex == rowIndex) {
          row = row.animate().shake(hz: 8, offset: const Offset(8, 0), duration: 400.ms);
        }

        return row;
      }),
    );
  }
}

class _LogicTile extends StatelessWidget {
  final String letter;
  final bool isSubmitted;
  final bool hasLetter;
  final int delay;
  final bool isActiveRow; // Added active row flag

  const _LogicTile({
    required this.letter,
    required this.isSubmitted,
    required this.hasLetter,
    this.delay = 0,
    this.isActiveRow = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Neutral colors — never reveal correct/present/absent per tile
    final bgColor = isSubmitted
        ? (isDark ? AppColors.darkSurface : const Color(0xFFF1F5F9))
        : Colors.transparent;

    final borderColor = hasLetter
        ? (isDark ? AppColors.darkSecondaryText : const Color(0xFF94A3B8))
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    final textColor = isDark ? AppColors.darkFg : AppColors.lightFg;

    Widget tile = Container(
      width: 58,
      height: 58,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: isActiveRow ? 2.5 : 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isActiveRow
            ? [
                BoxShadow(
                  color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.2),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ]
            : (isSubmitted
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : null),
      ),
      alignment: Alignment.center,
      child: Text(
        letter.trim(),
        style: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w700, // Inter 700
          color: textColor,
        ),
      ),
    );

    if (isSubmitted) {
      tile = tile.animate(delay: delay.ms).fadeIn(duration: 300.ms).scale(
            begin: const Offset(0.95, 0.95),
            end: const Offset(1.0, 1.0),
            duration: 300.ms,
            curve: Curves.easeOutCubic,
          );
    } else if (hasLetter) {
      tile = tile.animate().scale(
            begin: const Offset(0.9, 0.9),
            duration: 100.ms,
            curve: Curves.easeOut,
          );
    }

    return tile;
  }
}

class _FeedbackBadge extends StatelessWidget {
  final int count;
  final Color activeColor;
  final int delay;

  const _FeedbackBadge({
    required this.count,
    required this.activeColor,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Zero values use dark grey
    final isZero = count == 0;
    final color = isZero ? (isDark ? const Color(0xFF4B5563) : const Color(0xFF9CA3AF)) : activeColor;

    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.15),
        border: Border.all(color: color, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700, // Inter 700
          color: color,
        ),
      ),
    )
        .animate(delay: delay.ms)
        .fadeIn(duration: 300.ms)
        .scale(begin: const Offset(0.6, 0.6), duration: 400.ms, curve: Curves.easeOutBack);
  }
}
