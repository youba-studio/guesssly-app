import 'package:flutter/material.dart';
import '../core/game_engine.dart';
import '../core/theme.dart';

class KeyboardWidget extends StatelessWidget {
  final Function(String) onKeyPressed;
  final VoidCallback onEnterPressed;
  final VoidCallback onBackspacePressed;
  final Map<String, LetterState> letterStates;
  final bool isChecking;

  const KeyboardWidget({
    super.key,
    required this.onKeyPressed,
    required this.onEnterPressed,
    required this.onBackspacePressed,
    required this.letterStates,
    this.isChecking = false,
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
              isChecking: key == 'ENTER' ? isChecking : false,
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
  final bool isChecking;

  const _KeyWidget({
    required this.label,
    required this.state,
    required this.isAction,
    required this.onTap,
    this.isChecking = false,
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
        return AppColors.emptyKey(isDark);
    }
  }

  Color _getTextColor(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (state == LetterState.empty || state == LetterState.tbd) {
      return isDark ? Colors.white : Colors.black;
    }
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Widget content;
    if (label == 'BACKSPACE') {
      content = const Icon(Icons.backspace_outlined, size: 22);
    } else if (label == 'ENTER' && isChecking) {
      final color = _getTextColor(context);
      content = SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: color),
      );
    } else {
      content = Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: isAction ? 14 : 18,
          color: _getTextColor(context),
        ),
      );
    }

    return Expanded(
      flex: isAction ? 16 : 10,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.5, vertical: 4.5),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            splashColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.1),
            highlightColor: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.05),
            child: Ink(
              height: 56,
              decoration: BoxDecoration(
                color: _getBackgroundColor(context),
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}

