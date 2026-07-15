import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/game_engine.dart';

class BoardWidget extends StatelessWidget {
  final List<String> guesses;
  final String currentGuess;
  final String answer;

  const BoardWidget({
    super.key,
    required this.guesses,
    required this.currentGuess,
    required this.answer,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(6, (rowIndex) {
        String word = '';
        bool isSubmittedRow = false;

        if (rowIndex < guesses.length) {
          word = guesses[rowIndex];
          isSubmittedRow = true;
        } else if (rowIndex == guesses.length) {
          word = currentGuess;
        }

        word = word.padRight(5, ' ');

        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (colIndex) {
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
    switch (state) {
      case LetterState.correct:
        return Colors.green;
      case LetterState.present:
        return Colors.amber;
      case LetterState.absent:
        return Colors.grey.shade700;
      case LetterState.tbd:
      case LetterState.empty:
        return Colors.transparent;
    }
  }

  Color _getBorderColor(BuildContext context) {
    if (state == LetterState.tbd || state == LetterState.empty) {
      return letter != ' ' ? Colors.grey.shade500 : Colors.grey.shade800;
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
    Widget tile = Container(
      width: 60,
      height: 60,
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _getBackgroundColor(context),
        border: Border.all(color: _getBorderColor(context), width: 2),
        borderRadius: BorderRadius.circular(8),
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
