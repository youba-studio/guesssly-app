enum FeedbackMode { wordle, logic }

class GameConfig {
  final String title;
  final int wordLength;
  final int maxGuesses;
  final String answerFile;
  final String storageKey;
  final String statisticsKey;
  final bool isDaily;
  final FeedbackMode feedbackMode;

  const GameConfig({
    required this.title,
    required this.wordLength,
    required this.maxGuesses,
    required this.answerFile,
    required this.storageKey,
    required this.statisticsKey,
    required this.isDaily,
    this.feedbackMode = FeedbackMode.wordle,
  });

  bool get isLogicMode => feedbackMode == FeedbackMode.logic;

  static const GameConfig dailyGuessly = GameConfig(
    title: 'Daily Guessly',
    wordLength: 5,
    maxGuesses: 6,
    answerFile: 'answers.json',
    storageKey: 'guessly_daily_state',
    statisticsKey: 'guessly_daily_stats',
    isDaily: true,
  );

  static const GameConfig guesslyHard = GameConfig(
    title: 'Guessly Hard',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'hard_answers.json',
    storageKey: 'guessly_hard_state',
    statisticsKey: 'guessly_hard_stats',
    isDaily: true,
  );

  static const GameConfig practiceHard = GameConfig(
    title: 'Practice Hard',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'hard_answers.json',
    storageKey: 'guessly_practice_hard_state',
    statisticsKey: 'guessly_practice_hard_stats',
    isDaily: false,
  );

  static const GameConfig guesslyLogic = GameConfig(
    title: 'Guessly Logic',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'logic_answers.json',
    storageKey: 'guessly_logic_state',
    statisticsKey: 'guessly_logic_stats',
    isDaily: true,
    feedbackMode: FeedbackMode.logic,
  );

  static const GameConfig practiceLogic = GameConfig(
    title: 'Practice Logic',
    wordLength: 4,
    maxGuesses: 8,
    answerFile: 'logic_answers.json',
    storageKey: 'guessly_practice_logic_state',
    statisticsKey: 'guessly_practice_logic_stats',
    isDaily: false,
    feedbackMode: FeedbackMode.logic,
  );
}
