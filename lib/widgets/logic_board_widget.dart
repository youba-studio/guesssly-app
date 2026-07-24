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

  const LogicBoardWidget({
    super.key,
    required this.guesses,
    required this.currentGuess,
    required this.answer,
    required this.config,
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

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The tiles — always neutral colored
              ...List.generate(config.wordLength, (colIndex) {
                String letter = word[colIndex];
                bool hasLetter = letter != ' ';

                return _LogicTile(
                  letter: letter,
                  isSubmitted: isSubmittedRow,
                  hasLetter: hasLetter,
                  delay: isSubmittedRow ? colIndex * 100 : 0,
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
                            color: AppColors.lightSuccess,
                            delay: config.wordLength * 100 + 200,
                          ),
                          const SizedBox(width: 6),
                          _FeedbackBadge(
                            count: feedback.yellowCount,
                            color: AppColors.lightPresent,
                            delay: config.wordLength * 100 + 400,
                          ),
                        ],
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _LogicTile extends StatelessWidget {
  final String letter;
  final bool isSubmitted;
  final bool hasLetter;
  final int delay;

  const _LogicTile({
    required this.letter,
    required this.isSubmitted,
    required this.hasLetter,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Neutral colors — never reveal correct/present/absent per tile
    final bgColor = isSubmitted
        ? (isDark ? const Color(0xFF1E2230) : const Color(0xFFE8E8EC))
        : Colors.transparent;

    final borderColor = hasLetter
        ? (isDark ? const Color(0xFF4A5068) : const Color(0xFFAAAAAA))
        : (isDark ? Colors.grey.shade800 : Colors.grey.shade300);

    final textColor = isDark ? Colors.white : Colors.black;

    Widget tile = Container(
      width: 56,
      height: 56,
      margin: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(14),
        boxShadow: isSubmitted
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        letter.trim(),
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: textColor,
          letterSpacing: 1,
        ),
      ),
    );

    if (isSubmitted) {
      tile = tile.animate(delay: delay.ms).fadeIn(duration: 300.ms).scale(
            begin: const Offset(0.9, 0.9),
            end: const Offset(1.0, 1.0),
            duration: 300.ms,
          );
    } else if (hasLetter) {
      tile = tile.animate().scale(
            begin: const Offset(0.85, 0.85),
            duration: 80.ms,
          );
    }

    return tile;
  }
}

class _FeedbackBadge extends StatelessWidget {
  final int count;
  final Color color;
  final int delay;

  const _FeedbackBadge({
    required this.count,
    required this.color,
    this.delay = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.2),
        border: Border.all(color: color, width: 2),
      ),
      alignment: Alignment.center,
      child: Text(
        '$count',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    )
        .animate(delay: delay.ms)
        .fadeIn(duration: 250.ms)
        .scale(begin: const Offset(0.5, 0.5), duration: 250.ms, curve: Curves.elasticOut);
  }
}
