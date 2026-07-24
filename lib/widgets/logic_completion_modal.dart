import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/statistics.dart';
import '../core/models/game_config.dart';
import '../core/theme.dart';
import '../screens/logic_game_screen.dart';
import '../core/game_engine.dart';

class LogicCompletionModal extends StatelessWidget {
  final GameStatistics stats;
  final GameConfig config;
  final String answer;
  final Duration elapsedTime;

  const LogicCompletionModal({
    super.key,
    required this.stats,
    required this.config,
    required this.answer,
    required this.elapsedTime,
  });

  static void show(BuildContext context, GameStatistics stats, GameConfig config, String answer, Duration elapsedTime) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder: (_) => LogicCompletionModal(stats: stats, config: config, answer: answer, elapsedTime: elapsedTime),
    );
  }

  String _formatDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _shareResult(BuildContext context) {
    final attempts = stats.isGameWon ? stats.currentGuesses.length : 'X';
    final sb = StringBuffer();
    sb.writeln('Guessly Logic 🧠');
    sb.writeln('$attempts/${config.maxGuesses}');
    sb.writeln();

    for (final guess in stats.currentGuesses) {
      final feedback = GameEngine.evaluateLogic(guess, answer);
      sb.writeln('$guess 🟢${feedback.greenCount} 🟡${feedback.yellowCount}');
    }

    Clipboard.setData(ClipboardData(text: sb.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied to clipboard!')),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Dialog(
        backgroundColor: (isDark ? Colors.grey[900] : Colors.white)!.withValues(alpha: 0.85),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  stats.isGameWon ? '🎉 Brilliant Deduction!' : '😔 Out of guesses!',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                const Text('The answer was', style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 8),
                Text(
                  answer,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 4,
                    color: primaryColor,
                  ),
                ),
                const SizedBox(height: 24),
                // Quick stats
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (stats.isGameWon)
                      _buildStat('Attempts', stats.currentGuesses.length.toString()),
                    _buildStat('Time', _formatDuration(elapsedTime)),
                    _buildStat('Streak', stats.currentStreak.toString()),
                  ],
                ),
                const SizedBox(height: 32),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.share),
                    label: const Text('Share Result', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    onPressed: () => _shareResult(context),
                  ),
                ),
                const SizedBox(height: 12),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    icon: const Icon(Icons.replay),
                    label: const Text('Play Again', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LogicGameScreen(config: GameConfig.practiceLogic)),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close dialog
                    Navigator.pop(context); // Go back to Home
                  },
                  child: const Text('Back to Guessly'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
