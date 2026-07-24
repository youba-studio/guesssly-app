import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/theme.dart';
import '../core/models/game_config.dart';

class LogicHelpModal extends StatelessWidget {
  final GameConfig config;
  const LogicHelpModal({super.key, required this.config});

  static void show(BuildContext context, GameConfig config) {
    showDialog(context: context, builder: (_) => LogicHelpModal(config: config));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
      child: Dialog(
        backgroundColor: (isDark ? Colors.grey[900] : Colors.white)!.withValues(alpha: 0.92),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                      Row(
                        children: [
                          Icon(Icons.psychology, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary),
                          const SizedBox(width: 8),
                          const Text(
                            'How To Play',
                            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Guess the ${config.wordLength}-letter word in ${config.maxGuesses} tries.',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '• Individual letters are NEVER highlighted.\n'
                    '• After each guess you only see two numbers:\n'
                    '  🟢 How many letters are correct AND in the right spot\n'
                    '  🟡 How many letters exist but are in the wrong spot\n'
                    '• You must deduce the answer from these counts alone.',
                    style: TextStyle(fontSize: 14, height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  const Text('Examples', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  _buildExample(
                    context,
                    word: 'SOUL',
                    green: 0,
                    yellow: 0,
                    explanation: 'None of these letters appear in the answer.',
                  ),
                  const SizedBox(height: 16),

                  _buildExample(
                    context,
                    word: 'HEAD',
                    green: 0,
                    yellow: 2,
                    explanation: 'Exactly 2 letters exist in the answer, but neither is in the correct position. You must figure out which 2.',
                  ),
                  const SizedBox(height: 16),

                  _buildExample(
                    context,
                    word: 'PAID',
                    green: 1,
                    yellow: 0,
                    explanation: 'Exactly 1 letter is correct AND already in its correct position. No other letters appear.',
                  ),
                  const SizedBox(height: 24),

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (isDark ? AppColors.darkPrimary : AppColors.lightPrimary).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lightbulb_outline, color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary, size: 20),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text(
                            'This is a pure deduction game. Use the counts to eliminate possibilities and narrow down the answer.',
                            style: TextStyle(fontSize: 13, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ).animate().fadeIn(duration: 200.ms).scale(begin: const Offset(0.95, 0.95), duration: 200.ms),
    );
  }

  Widget _buildExample(
    BuildContext context, {
    required String word,
    required int green,
    required int yellow,
    required String explanation,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Neutral tiles showing the word
            ...word.split('').map((letter) => Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2230) : const Color(0xFFE8E8EC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? const Color(0xFF4A5068) : const Color(0xFFAAAAAA),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                )),
            const SizedBox(width: 12),
            // Green badge
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightSuccess.withValues(alpha: 0.2),
                border: Border.all(color: AppColors.lightSuccess, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '$green',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.lightSuccess),
              ),
            ),
            const SizedBox(width: 4),
            // Yellow badge
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.lightPresent.withValues(alpha: 0.2),
                border: Border.all(color: AppColors.lightPresent, width: 2),
              ),
              alignment: Alignment.center,
              child: Text(
                '$yellow',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.lightPresent),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          explanation,
          style: TextStyle(
            fontSize: 13,
            color: isDark ? Colors.grey[400] : Colors.grey[700],
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
