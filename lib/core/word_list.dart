import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'models/game_config.dart';
import 'package:http/http.dart' as http;

class WordList {
  static List<String> answers = [];
  static final Map<String, bool> _validatedWords = {};
  static int _currentWordLength = 5;

  static Future<void> load(GameConfig config) async {
    _currentWordLength = config.wordLength;
    final answersStr = await rootBundle.loadString('assets/data/${config.answerFile}');
    answers = List<String>.from(json.decode(answersStr));
    _validatedWords.clear(); // Clear cache when switching modes
  }

  static Future<bool> isValidWord(String word) async {
    final lowerWord = word.toLowerCase();

    // Reject if wrong length
    if (lowerWord.length != _currentWordLength) return false;

    // The answer itself is always valid
    if (answers.contains(lowerWord)) return true;

    // Check local cache to avoid redundant API calls
    if (_validatedWords.containsKey(lowerWord)) {
      return _validatedWords[lowerWord]!;
    }

    // Validate via dictionary API
    try {
      final uri = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$lowerWord');
      final response = await http.get(uri).timeout(const Duration(seconds: 5));

      final isValid = response.statusCode == 200;
      _validatedWords[lowerWord] = isValid;
      return isValid;
    } catch (_) {
      // Network error: fail-open so players aren't blocked by connectivity
      _validatedWords[lowerWord] = true;
      return true;
    }
  }

  static String getDailyWord(DateTime date, GameConfig config) {
    if (!config.isDaily) {
      final random = Random();
      return answers[random.nextInt(answers.length)].toUpperCase();
    }
    final epoch = DateTime(2024, 1, 1);
    final diff = date.difference(epoch).inDays;
    return answers[diff % answers.length].toUpperCase();
  }
}
