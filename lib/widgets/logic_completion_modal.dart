import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/statistics.dart';
import '../core/models/game_config.dart';
import '../core/theme.dart';
import '../core/game_engine.dart';

class LogicCompletionModal extends StatefulWidget {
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
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (_) => LogicCompletionModal(stats: stats, config: config, answer: answer, elapsedTime: elapsedTime),
    );
  }

  @override
  State<LogicCompletionModal> createState() => _LogicCompletionModalState();
}

class _LogicCompletionModalState extends State<LogicCompletionModal> {
  Timer? _timer;
  Duration _timeUntilMidnight = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    setState(() {
      _timeUntilMidnight = nextMidnight.difference(now);
    });
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _shareResult() {
    final attempts = widget.stats.isGameWon ? widget.stats.currentGuesses.length : 'X';
    final sb = StringBuffer();
    sb.writeln('Guessly Logic #${widget.stats.gamesPlayed} - $attempts/${widget.config.maxGuesses}');
    
    for (final guess in widget.stats.currentGuesses) {
      final feedback = GameEngine.evaluateLogic(guess, widget.answer);
      sb.writeln('🟢${feedback.greenCount} 🟡${feedback.yellowCount}');
    }

    Clipboard.setData(ClipboardData(text: sb.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Result copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkSurface : Colors.white;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final dividerColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final winPercent = widget.stats.gamesPlayed == 0
        ? 0
        : ((widget.stats.gamesWon / widget.stats.gamesPlayed) * 100).round();

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Dialog(
        backgroundColor: bgColor.withValues(alpha: 0.85),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: dividerColor.withValues(alpha: 0.5), width: 1),
        ),
        elevation: 24,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'STATISTICS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStat('Played', widget.stats.gamesPlayed.toString(), isDark),
                    _buildStat('Win %', '$winPercent', isDark),
                    _buildStat('Streak', widget.stats.currentStreak.toString(), isDark),
                    _buildStat('Max', widget.stats.maxStreak.toString(), isDark),
                  ],
                ),
                const SizedBox(height: 24),
                Divider(color: dividerColor),
                const SizedBox(height: 16),
                
                Text(
                  'NEXT GUESSLY LOGIC',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkSecondaryText : Colors.grey[600],
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(_timeUntilMidnight),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: _shareResult,
                    child: const Text('SHARE', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1)),
                  ),
                ),
                const SizedBox(height: 16),
                
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    foregroundColor: isDark ? AppColors.darkSecondaryText : Colors.grey[700],
                    textStyle: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Close'),
                )
              ],
            ),
          ),
        ),
      ).animate().fadeIn(duration: 200.ms).scale(begin: const Offset(0.95, 0.95), duration: 200.ms, curve: Curves.easeOutCubic),
    );
  }

  Widget _buildStat(String label, String value, bool isDark) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isDark ? AppColors.darkSecondaryText : Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
