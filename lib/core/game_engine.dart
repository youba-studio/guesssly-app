enum LetterState {
  empty,
  tbd,
  absent,
  present,
  correct
}

class GameEngine {
  static List<LetterState> evaluateGuess(String guess, String answer) {
    List<LetterState> result = List.filled(5, LetterState.absent);
    List<String> answerChars = answer.split('');
    List<String> guessChars = guess.split('');

    // First pass: find correct letters
    for (int i = 0; i < 5; i++) {
      if (guessChars[i] == answerChars[i]) {
        result[i] = LetterState.correct;
        answerChars[i] = ''; // mark as used
      }
    }

    // Second pass: find present letters
    for (int i = 0; i < 5; i++) {
      if (result[i] != LetterState.correct && answerChars.contains(guessChars[i])) {
        result[i] = LetterState.present;
        answerChars[answerChars.indexOf(guessChars[i])] = ''; // mark as used
      }
    }

    return result;
  }
}
