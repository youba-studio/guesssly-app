import 'dart:convert';
import 'package:flutter/services.dart';

class WordList {
  static List<String> allowedWords = [];
  static List<String> answers = [];

  static Future<void> load() async {
    final allowedStr = await rootBundle.loadString('assets/data/allowed.json');
    final answersStr = await rootBundle.loadString('assets/data/answers.json');

    allowedWords = List<String>.from(json.decode(allowedStr));
    answers = List<String>.from(json.decode(answersStr));
  }

  static bool isValidWord(String word) {
    return allowedWords.contains(word.toLowerCase()) || answers.contains(word.toLowerCase());
  }

  static String getDailyWord(DateTime date) {
    final epoch = DateTime(2024, 1, 1);
    final diff = date.difference(epoch).inDays;
    return answers[diff % answers.length].toUpperCase();
  }
}
