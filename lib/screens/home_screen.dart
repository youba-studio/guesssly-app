import 'package:flutter/material.dart';
import '../core/models/game_config.dart';
import '../core/theme.dart';
import 'game_screen.dart';
import 'logic_game_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final bgColor = isDark ? AppColors.darkBg : AppColors.lightBg;

    return Scaffold(
      backgroundColor: bgColor,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(-0.6, -1.0),
            radius: 1.5,
            colors: [
              primaryColor.withValues(alpha: 0.14),
              Colors.transparent,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 1),
                Text(
                  'GUESSLY',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 8,
                    color: isDark ? AppColors.darkFg : AppColors.lightFg,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'The ultimate word puzzle experience',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const Spacer(flex: 2),
                
                _buildGameModeCard(
                  context,
                  title: 'Daily Guessly',
                  subtitle: 'The classic 5-letter daily puzzle',
                  icon: Icons.calendar_today,
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GameScreen(config: GameConfig.dailyGuessly)),
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                _buildGameModeCard(
                  context,
                  title: 'Guessly Hard',
                  subtitle: '4 letters, 8 guesses. Are you ready?',
                  icon: Icons.local_fire_department,
                  color: primaryColor,
                  isPremium: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const GameScreen(config: GameConfig.guesslyHard)),
                    );
                  },
                ),
                const SizedBox(height: 16),

                _buildGameModeCard(
                  context,
                  title: 'Guessly Logic',
                  subtitle: 'Pure deduction. No letter clues.',
                  icon: Icons.psychology,
                  color: Colors.indigo,
                  isPremium: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LogicGameScreen(config: GameConfig.guesslyLogic)),
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                _buildGameModeCard(
                  context,
                  title: 'Practice Mode',
                  subtitle: 'Unlimited random puzzles',
                  icon: Icons.replay,
                  color: Colors.blueGrey,
                  onTap: () {
                    // Show a quick dialog to choose between Hard and Logic practice
                    _showPracticeMenu(context);
                  },
                ),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPracticeMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: isDark ? Colors.grey[900] : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select Practice Mode', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 24),
              ListTile(
                leading: const Icon(Icons.local_fire_department, color: Colors.orange),
                title: const Text('Practice Hard', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Standard rules, 4 letters'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GameScreen(config: GameConfig.practiceHard)),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.psychology, color: Colors.indigo),
                title: const Text('Practice Logic', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Deduction only, no letter clues'),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LogicGameScreen(config: GameConfig.practiceLogic)),
                  );
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      }
    );
  }

  Widget _buildGameModeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    bool isPremium = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? Colors.grey[900] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isPremium ? color.withValues(alpha: 0.5) : (isDark ? Colors.grey[800]! : Colors.grey[300]!),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
