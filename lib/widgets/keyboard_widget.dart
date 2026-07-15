import 'package:flutter/material.dart';
import '../core/game_engine.dart';

class KeyboardWidget extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onEnterPressed;
  final VoidCallback onBackspacePressed;
  final Map<String, LetterState> letterStates;

  const KeyboardWidget({
    super.key,
    required this.onKeyPressed,
    required this.onEnterPressed,
    required this.onBackspacePressed,
    required this.letterStates,
  });

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P'],
      ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L'],
      ['ENTER', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', 'BACKSPACE']
    ];

    return Column(
      children: rows.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((key) {
            bool isAction = key == 'ENTER' || key == 'BACKSPACE';
            LetterState state = letterStates[key] ?? LetterState.empty;
            
            return _KeyWidget(
              label: key,
              state: state,
              isAction: isAction,
              onTap: () {
                if (key == 'ENTER') {
                  onEnterPressed();
                } else if (key == 'BACKSPACE') {
                  onBackspacePressed();
                } else {
                  onKeyPressed(key);
                }
              },
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}

class _KeyWidget extends StatelessWidget {
  final String label;
  final LetterState state;
  final bool isAction;
  final VoidCallback onTap;

  const _KeyWidget({
    required this.label,
    required this.state,
    required this.isAction,
    required this.onTap,
  });

  Color _getBackgroundColor(BuildContext context) {
    switch (state) {
      case LetterState.correct:
        return Colors.green;
      case LetterState.present:
        return Colors.amber;
      case LetterState.absent:
        return Colors.grey.shade800;
      case LetterState.tbd:
      case LetterState.empty:
        return Colors.grey.shade400; // light mode logic can be adapted later
    }
  }

  Color _getTextColor(BuildContext context) {
    if (state == LetterState.empty || state == LetterState.tbd) {
      return Colors.black;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    Widget content;
    if (label == 'BACKSPACE') {
      content = const Icon(Icons.backspace_outlined, size: 20);
    } else {
      content = Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isAction ? 12 : 16,
          color: _getTextColor(context),
        ),
      );
    }

    return Expanded(
      flex: isAction ? 15 : 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0, vertical: 4.0),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(4),
          child: Container(
            height: 50,
            decoration: BoxDecoration(
              color: _getBackgroundColor(context),
              borderRadius: BorderRadius.circular(4),
            ),
            alignment: Alignment.center,
            child: content,
          ),
        ),
      ),
    );
  }
}
