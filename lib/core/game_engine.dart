enum LetterState {
  empty,
  tbd,
  absent,
  present,
  correct
}

class GameEngine {
  static List<LetterState> evaluateGuess(String guess, String answer) {
    int length = answer.length;
    List<LetterState> result = List.filled(length, LetterState.absent);
    List<String> answerChars = answer.split('');
    List<String> guessChars = guess.split('');

    // First pass: find correct letters
    for (int i = 0; i < length; i++) {
      if (guessChars[i] == answerChars[i]) {
        result[i] = LetterState.correct;
        answerChars[i] = ''; // mark as used
      }
    }

    // Second pass: find present letters
    for (int i = 0; i < length; i++) {
      if (result[i] != LetterState.correct && answerChars.contains(guessChars[i])) {
        result[i] = LetterState.present;
        answerChars[answerChars.indexOf(guessChars[i])] = ''; // mark as used
      }
    }

    return result;
  }

  /// Returns only aggregate counts for Logic mode — never reveals which tiles are green/yellow.
  static ({int greenCount, int yellowCount}) evaluateLogic(String guess, String answer) {
    final perTile = evaluateGuess(guess, answer);
    int green = 0;
    int yellow = 0;
    for (final state in perTile) {
      if (state == LetterState.correct) green++;
      if (state == LetterState.present) yellow++;
    }
    return (greenCount: green, yellowCount: yellow);
  }
}
