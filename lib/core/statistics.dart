import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GameStatistics {
  int gamesPlayed = 0;
  int gamesWon = 0;
  int currentStreak = 0;
  int maxStreak = 0;
  List<int> guessesDistribution = List.filled(6, 0);
  
  // Daily game state
  List<String> currentGuesses = [];
  String lastPlayedDate = '';
  bool isGameWon = false;
  bool isGameLost = false;

  GameStatistics();

  GameStatistics.fromJson(Map<String, dynamic> json) {
    gamesPlayed = json['gamesPlayed'] ?? 0;
    gamesWon = json['gamesWon'] ?? 0;
    currentStreak = json['currentStreak'] ?? 0;
    maxStreak = json['maxStreak'] ?? 0;
    if (json['guessesDistribution'] != null) {
      guessesDistribution = List<int>.from(json['guessesDistribution']);
    }
    
    if (json['currentGuesses'] != null) {
      currentGuesses = List<String>.from(json['currentGuesses']);
    }
    lastPlayedDate = json['lastPlayedDate'] ?? '';
    isGameWon = json['isGameWon'] ?? false;
    isGameLost = json['isGameLost'] ?? false;
  }

  Map<String, dynamic> toJson() {
    return {
      'gamesPlayed': gamesPlayed,
      'gamesWon': gamesWon,
      'currentStreak': currentStreak,
      'maxStreak': maxStreak,
      'guessesDistribution': guessesDistribution,
      'currentGuesses': currentGuesses,
      'lastPlayedDate': lastPlayedDate,
      'isGameWon': isGameWon,
      'isGameLost': isGameLost,
    };
  }

  static Future<GameStatistics> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('guessly_stats');
    if (data != null) {
      return GameStatistics.fromJson(json.decode(data));
    }
    return GameStatistics();
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('guessly_stats', json.encode(toJson()));
  }

  void resetDailyStateIfNewDay(String today) {
    if (lastPlayedDate != today) {
      lastPlayedDate = today;
      currentGuesses = [];
      isGameWon = false;
      isGameLost = false;
      save();
    }
  }

  void recordWin(int attempts) {
    gamesPlayed++;
    gamesWon++;
    currentStreak++;
    if (currentStreak > maxStreak) {
      maxStreak = currentStreak;
    }
    guessesDistribution[attempts - 1]++;
    isGameWon = true;
    save();
  }

  void recordLoss() {
    gamesPlayed++;
    currentStreak = 0;
    isGameLost = true;
    save();
  }
}
