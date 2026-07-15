import 'package:flutter/material.dart';

class HelpModal extends StatelessWidget {
  const HelpModal({super.key});

  static void show(BuildContext context) {
    showDialog(context: context, builder: (_) => const HelpModal());
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'How To Play',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Guess the word in 6 tries.',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 8),
                const Text('• Each guess must be a valid 5-letter word.'),
                const Text('• The color of the tiles will change to show how close your guess was.'),
                const SizedBox(height: 20),
                const Text('Examples', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildExampleRow('WEARY', [
                  _TileState.correct,
                  _TileState.none,
                  _TileState.none,
                  _TileState.none,
                  _TileState.none,
                ], isDark),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14),
                    children: const [
                      TextSpan(text: 'W', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' is in the word and in the correct spot.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildExampleRow('PILLS', [
                  _TileState.none,
                  _TileState.present,
                  _TileState.none,
                  _TileState.none,
                  _TileState.none,
                ], isDark),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14),
                    children: const [
                      TextSpan(text: 'I', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' is in the word but in the wrong spot.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildExampleRow('VAGUE', [
                  _TileState.none,
                  _TileState.none,
                  _TileState.none,
                  _TileState.absent,
                  _TileState.none,
                ], isDark),
                const SizedBox(height: 4),
                RichText(
                  text: TextSpan(
                    style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 14),
                    children: const [
                      TextSpan(text: 'U', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ' is not in the word in any spot.'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 8),
                const Text(
                  'A new word is available each day!',
                  style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExampleRow(String word, List<_TileState> states, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        Color bg;
        Color border;
        switch (states[i]) {
          case _TileState.correct:
            bg = Colors.green;
            border = Colors.green;
          case _TileState.present:
            bg = Colors.amber;
            border = Colors.amber;
          case _TileState.absent:
            bg = Colors.grey.shade700;
            border = Colors.grey.shade700;
          case _TileState.none:
            bg = Colors.transparent;
            border = isDark ? Colors.grey.shade600 : Colors.grey.shade400;
        }
        return Container(
          width: 40,
          height: 40,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.center,
          child: Text(
            word[i],
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: states[i] == _TileState.none
                  ? (isDark ? Colors.white : Colors.black)
                  : Colors.white,
            ),
          ),
        );
      }),
    );
  }
}

enum _TileState { correct, present, absent, none }
