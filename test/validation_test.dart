import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:guessly_app/core/word_list.dart';
import 'package:guessly_app/core/models/game_config.dart';

class TestHttpOverrides extends HttpOverrides {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null;

  group('Word Validation Pipeline Test', () {
    test('Daily Guessly (5-letter) validation tests', () async {
      await WordList.load(GameConfig.dailyGuessly);

      // Local valid words
      expect(await WordList.isValidWord('CRANE'), true);
      expect(await WordList.isValidWord('PLANT'), true);

      // Invalid words
      expect(await WordList.isValidWord('XUMMM'), false);
      expect(await WordList.isValidWord('FFFFF'), false);
      expect(await WordList.isValidWord('QQQQQ'), false);
      expect(await WordList.isValidWord('ZXCVB'), false);
    });

    test('Guessly Hard / Logic (4-letter) validation tests', () async {
      await WordList.load(GameConfig.guesslyLogic);

      // Valid English 4-letter words (some may be in local dict, some may hit API)
      expect(await WordList.isValidWord('HEAD'), true);
      expect(await WordList.isValidWord('MAKE'), true);
      expect(await WordList.isValidWord('SOUL'), true);
      expect(await WordList.isValidWord('LAND'), true);
      expect(await WordList.isValidWord('HART'), true);
      expect(await WordList.isValidWord('ZOON'), true); 
      expect(await WordList.isValidWord('BATH'), true); 

      // Invalid 4-letter words (must hit API and fail)
      expect(await WordList.isValidWord('XUMM'), false);
      expect(await WordList.isValidWord('FFFF'), false);
      expect(await WordList.isValidWord('QQQQ'), false);
      expect(await WordList.isValidWord('AAAA'), false);
      expect(await WordList.isValidWord('DDDD'), false);
      expect(await WordList.isValidWord('ZXCV'), false);
      expect(await WordList.isValidWord('QWER'), false);
      expect(await WordList.isValidWord('BBBB'), false);
      expect(await WordList.isValidWord('CCCC'), false);
      expect(await WordList.isValidWord('ZZZZ'), false);
      expect(await WordList.isValidWord('XYLY'), false); // Testing a word that looks like a word but might not be in dictionary API
    });
  });
}
