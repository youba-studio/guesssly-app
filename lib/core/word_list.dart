import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'models/game_config.dart';
import 'package:http/http.dart' as http;

class WordList {
  static List<String> answers = [];
  static Set<String> allowedWords = {};
  static final Map<String, bool> _validatedWords = {};
  static int _currentWordLength = 5;

  static Future<void> load(GameConfig config) async {
    _currentWordLength = config.wordLength;

    // Load mode specific answer list
    final answersStr = await rootBundle.loadString('assets/data/${config.answerFile}');
    final List<dynamic> jsonAnswers = json.decode(answersStr);
    answers = jsonAnswers.map((w) => w.toString().trim().toLowerCase()).toList();

    // Populate local allowedWords set if not loaded yet
    if (allowedWords.isEmpty) {
      try {
        final allowedStr = await rootBundle.loadString('assets/data/allowed.json');
        final List<dynamic> jsonAllowed = json.decode(allowedStr);
        allowedWords = jsonAllowed.map((w) => w.toString().trim().toLowerCase()).toSet();
      } catch (e) {
        debugPrint('Error loading allowed.json: $e');
      }
    }

    // Always include answers from current mode in allowedWords set
    allowedWords.addAll(answers);

    _validatedWords.clear(); // Clear cache when switching modes
  }

  static Future<bool> isValidWord(String word) async {
    final cleanWord = word.trim().toLowerCase();

    // Reject if empty or wrong length
    if (cleanWord.isEmpty || cleanWord.length != _currentWordLength) {
      return false;
    }

    debugPrint('Guess: $cleanWord');

    // Check in-memory cache
    if (_validatedWords.containsKey(cleanWord)) {
      final cachedResult = _validatedWords[cleanWord]!;
      debugPrint('Checking local dictionary...');
      debugPrint('Found in cache: $cachedResult');
      return cachedResult;
    }

    debugPrint('Checking local dictionary...');

    // STEP 1: Check local dictionary Set<String>
    if (allowedWords.contains(cleanWord) || answers.contains(cleanWord)) {
      debugPrint('Found locally: true');
      debugPrint('Accepted locally.');
      _validatedWords[cleanWord] = true;
      return true;
    }

    debugPrint('Found locally: false');

    // STEP 2: Call Dictionary API if not found locally
    debugPrint('Calling Dictionary API...');
    try {
      final uri = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$cleanWord');
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'GuesslyApp/1.0'},
      ).timeout(const Duration(seconds: 5));

      debugPrint('Response Code: ${response.statusCode}');

      // STEP 3: Interpret Response
      if (response.statusCode == 200) {
        debugPrint('Result: VALID');
        _validatedWords[cleanWord] = true;
        return true;
      } else if (response.statusCode == 404) {
        debugPrint('Result: INVALID');
        debugPrint('Rejecting guess.');
        _validatedWords[cleanWord] = false;
        return false;
      } else {
        debugPrint('Network Error');
        _validatedWords[cleanWord] = false;
        return false;
      }
    } catch (e) {
      debugPrint('Network Error: $e');
      _validatedWords[cleanWord] = false;
      return false;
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

