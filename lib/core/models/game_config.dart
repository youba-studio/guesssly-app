class GameConfig {
  final String title;
  final int wordLength;
  final int maxGuesses;
  final String answerFile;
  final String allowedFile;
  final String storageKey;
  final String statisticsKey;
  final bool isDaily;

  const GameConfig({
    required this.title,
    required this.wordLength,
    required this.maxGuesses,
    required this.answerFile,
    required this.allowedFile,
    required this.storageKey,
    required this.statisticsKey,
    required this.isDaily,
  });

  static const GameConfig dailyGuessly = GameConfig(
    title: 'Daily Guessly',
    wordLength: 5,
    maxGuesses: 6,
    answerFile: 'answers.json',
    allowedFile: 'allowed.json',
    storageKey: 'guessly_daily_state',
    statisticsKey: 'guessly_daily_stats',
    isDaily: true,
  );

  static const GameConfig guesslyHard = GameConfig(
    title: 'Guessly Hard',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'hard_answers.json',
    allowedFile: 'hard_allowed.json',
    storageKey: 'guessly_hard_state',
    statisticsKey: 'guessly_hard_stats',
    isDaily: true, // It says "Daily Hard" in the spec
  );

  static const GameConfig practiceHard = GameConfig(
    title: 'Practice Hard',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'hard_answers.json',
    allowedFile: 'hard_allowed.json',
    storageKey: 'guessly_practice_hard_state',
    statisticsKey: 'guessly_practice_hard_stats', // Won't actually affect daily stats
    isDaily: false,
  );
}
