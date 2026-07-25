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
  static int totalApiRequests = 0;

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

    debugPrint('\n----------------------------');
    debugPrint('Guess: ${cleanWord.toUpperCase()}');

    // Check in-memory cache
    if (_validatedWords.containsKey(cleanWord)) {
      final cachedResult = _validatedWords[cleanWord]!;
      debugPrint('\nChecking local allowed.json...');
      debugPrint('Found in cache: $cachedResult');
      debugPrint('Skipping API call.');
      debugPrint('\nFinal Result: ${cachedResult ? 'VALID' : 'INVALID'}');
      debugPrint('Total API requests this session: $totalApiRequests');
      debugPrint('----------------------------\n');
      return cachedResult;
    }

    debugPrint('\nChecking local allowed.json...');

    // STEP 1: Check local dictionary Set<String>
    if (allowedWords.contains(cleanWord) || answers.contains(cleanWord)) {
      debugPrint('Found locally: true');
      debugPrint('\nSkipping API call.');
      debugPrint('\nFinal Result: VALID');
      debugPrint('Total API requests this session: $totalApiRequests');
      debugPrint('----------------------------\n');
      _validatedWords[cleanWord] = true;
      return true;
    }

    debugPrint('Found locally: false');

    // STEP 2: Call Dictionary API if not found locally
    debugPrint('\nCalling Dictionary API...');
    totalApiRequests++;

    try {
      final uri = Uri.parse('https://api.dictionaryapi.dev/api/v2/entries/en/$cleanWord');
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'GuesslyApp/1.0'},
      ).timeout(const Duration(seconds: 5));

      debugPrint('\nHTTP Status: ${response.statusCode}');

      // STEP 3: Interpret Response
      if (response.statusCode == 200) {
        debugPrint('\nFinal Result: VALID');
        debugPrint('Total API requests this session: $totalApiRequests');
        debugPrint('----------------------------\n');
        _validatedWords[cleanWord] = true;
        return true;
      } else if (response.statusCode == 404) {
        debugPrint('\nFinal Result: INVALID');
        debugPrint('Total API requests this session: $totalApiRequests');
        debugPrint('----------------------------\n');
        _validatedWords[cleanWord] = false;
        return false;
      } else {
        debugPrint('\nHTTP Status: ${response.statusCode} (Network Error)');
        debugPrint('Final Result: INVALID');
        debugPrint('Total API requests this session: $totalApiRequests');
        debugPrint('----------------------------\n');
        _validatedWords[cleanWord] = false;
        return false;
      }
    } catch (e) {
      debugPrint('\nNetwork Error: $e');
      debugPrint('Final Result: INVALID');
      debugPrint('Total API requests this session: $totalApiRequests');
      debugPrint('----------------------------\n');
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
