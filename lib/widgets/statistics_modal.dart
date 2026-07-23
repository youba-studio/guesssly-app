import 'dart:async';
import 'package:flutter/material.dart';
import '../core/statistics.dart';
import '../core/theme.dart';

class StatisticsModal extends StatefulWidget {
  final GameStatistics stats;

  const StatisticsModal({super.key, required this.stats});

  static void show(BuildContext context, GameStatistics stats) {
    showDialog(context: context, builder: (_) => StatisticsModal(stats: stats));
  }

  @override
  State<StatisticsModal> createState() => _StatisticsModalState();
}

class _StatisticsModalState extends State<StatisticsModal> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _calculateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _calculateRemaining();
    });
  }

  void _calculateRemaining() {
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    setState(() {
      _remaining = nextMidnight.difference(now);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.stats;
    final winPct = stats.gamesPlayed > 0
        ? (stats.gamesWon / stats.gamesPlayed * 100).round()
        : 0;
    final maxDist = stats.guessesDistribution.reduce((a, b) => a > b ? a : b);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Statistics',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Stat cards
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _StatCard(value: stats.gamesPlayed.toString(), label: 'Played'),
                    _StatCard(value: '$winPct', label: 'Win %'),
                    _StatCard(value: stats.currentStreak.toString(), label: 'Current\nStreak'),
                    _StatCard(value: stats.maxStreak.toString(), label: 'Max\nStreak'),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Guess Distribution',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                // Distribution bars
                ...List.generate(6, (i) {
                  final count = stats.guessesDistribution[i];
                  final fraction = maxDist > 0 ? count / maxDist : 0.0;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 16,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FractionallySizedBox(
                            widthFactor: fraction < 0.07 ? 0.07 : fraction,
                            alignment: Alignment.centerLeft,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Theme.of(context).brightness == Brightness.dark 
                                    ? AppColors.darkPrimary 
                                    : AppColors.lightPrimary,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              alignment: Alignment.centerRight,
                              child: Text(
                                '$count',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 12),
                const Text('Next Word', style: TextStyle(fontSize: 14)),
                const SizedBox(height: 4),
                Text(
                  _formatDuration(_remaining),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}
