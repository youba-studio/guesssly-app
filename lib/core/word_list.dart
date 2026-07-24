import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'models/game_config.dart';
import 'package:http/http.dart' as http;

class WordList {
  static List<String> allowedWords = [];
  static List<String> answers = [];
  static final Map<String, bool> _validatedWords = {};

  static int _currentWordLength = 5;

  static Future<void> load(GameConfig config) async {
    _currentWordLength = config.wordLength;
    final allowedStr = await rootBundle.loadString('assets/data/${config.allowedFile}');
    final answersStr = await rootBundle.loadString('assets/data/${config.answerFile}');

    allowedWords = List<String>.from(json.decode(allowedStr));
    answers = List<String>.from(json.decode(answersStr));
    _validatedWords.clear(); // Clear cache when mode changes
  }

  static Future<bool> isValidWord(String word) async {
    final lowerWord = word.toLowerCase();

    // 0. Reject if wrong length (shouldn't happen, but safety check)
    if (lowerWord.length != _currentWordLength) return false;

    // 1. Check local lists first
    if (allowedWords.contains(lowerWord) || answers.contains(lowerWord)) {
      return true;
    }

    // 2. Check local cache to prevent redundant API calls
    if (_validatedWords.containsKey(lowerWord)) {
      return _validatedWords[lowerWord]!;
    }

    // 3. Fallback to external dictionary API
    try {
      final uri = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$lowerWord');
      final response = await http.get(uri).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        _validatedWords[lowerWord] = true;
        return true;
      } else {
        _validatedWords[lowerWord] = false;
        return false;
      }
    } catch (e) {
      // Network error: fail open — accept the word so players aren't blocked
      // by connectivity issues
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
