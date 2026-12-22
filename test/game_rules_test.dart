import 'package:flutter_test/flutter_test.dart';
import 'package:reverse_way_guess/game/match.dart';
import 'package:reverse_way_guess/game/normalize.dart';
import 'package:reverse_way_guess/game/reverse.dart';
import 'package:reverse_way_guess/game/score.dart';
import 'package:reverse_way_guess/game/validate.dart';

void main() {
  const dictionary = {'garden', 'table', 'cat', 'kayak', 'level', 'planet'};

  test('reverse garden becomes nedrag', () {
    expect(reverseWord('garden'), 'nedrag');
    expect(reverseWord('Table'), 'elbat');
  });

  test('normalize lowercases and trims', () {
    expect(normalizeWord('  Table '), 'table');
  });

  test('palindromes are detected', () {
    expect(isPalindrome('kayak'), isTrue);
    expect(isPalindrome('level'), isTrue);
    expect(isPalindrome('garden'), isFalse);
  });

  test('setter validation rejects unfair words', () {
    expect(
      validateSetterWord('ab', dictionary: dictionary, usedWords: {}).issue,
      WordIssue.tooShort,
    );
    expect(
      validateSetterWord('hello!', dictionary: dictionary, usedWords: {}).issue,
      WordIssue.badCharacters,
    );
    expect(
      validateSetterWord(
        'abcdefghijklm',
        dictionary: dictionary,
        usedWords: {},
      ).issue,
      WordIssue.tooLong,
    );
    expect(
      validateSetterWord('kayak', dictionary: dictionary, usedWords: {}).issue,
      WordIssue.palindrome,
    );
    expect(
      validateSetterWord('zzzxq', dictionary: dictionary, usedWords: {}).issue,
      WordIssue.notInDictionary,
    );
    expect(
      validateSetterWord(
        'garden',
        dictionary: dictionary,
        usedWords: {'garden'},
      ).issue,
      WordIssue.alreadyUsed,
    );
    expect(
      validateSetterWord('Garden', dictionary: dictionary, usedWords: {}).word,
      'garden',
    );
  });

  test('guess match ignores case', () {
    expect(guessesMatch('Garden', 'garden'), isTrue);
    expect(guessesMatch('table', 'garden'), isFalse);
  });

  test('scoring rows, streak, and timer bonus', () {
    expect(
      scoreRound(
        const ScoreInput(
          correct: true,
          hint: HintLevel.none,
          cleanStreakBefore: 0,
          timerEnabled: false,
          secondsLimit: 0,
          secondsUsed: 0,
        ),
      ),
      10,
    );
    expect(
      scoreRound(
        const ScoreInput(
          correct: true,
          hint: HintLevel.spelling,
          cleanStreakBefore: 0,
          timerEnabled: false,
          secondsLimit: 0,
          secondsUsed: 0,
        ),
      ),
      5,
    );
    expect(
      scoreRound(
        const ScoreInput(
          correct: true,
          hint: HintLevel.firstLetter,
          cleanStreakBefore: 2,
          timerEnabled: false,
          secondsLimit: 0,
          secondsUsed: 0,
        ),
      ),
      3,
    );
    expect(
      scoreRound(
        const ScoreInput(
          correct: true,
          hint: HintLevel.none,
          cleanStreakBefore: 1,
          timerEnabled: true,
          secondsLimit: 30,
          secondsUsed: 10,
        ),
      ),
      14,
    );
    expect(
      scoreRound(
        const ScoreInput(
          correct: false,
          hint: HintLevel.none,
          cleanStreakBefore: 3,
          timerEnabled: false,
          secondsLimit: 0,
          secondsUsed: 0,
        ),
      ),
      0,
    );
  });

  test('roles swap and the match ends after the configured rounds', () {
    var state = MatchState(
      config: const MatchConfig(
        playerOne: 'Ada',
        playerTwo: 'Bea',
        roundsPerPlayer: 1,
      ),
    );
    expect(state.setterName, 'Ada');
    expect(state.guesserName, 'Bea');
    state = lockWord(state, 'garden', 'nedrag');
    state = openListen(state);
    state = finishGuess(state, guess: 'garden', correct: true, secondsUsed: 4);
    expect(state.scores, [0, 10]);
    state = advanceAfterReveal(state);
    expect(state.setterName, 'Bea');
    expect(state.guesserName, 'Ada');
    state = lockWord(state, 'table', 'elbat');
    state = openListen(state);
    state = finishGuess(state, guess: 'wrong', correct: false, secondsUsed: 4);
    state = advanceAfterReveal(state);
    expect(state.phase, MatchPhase.result);
    expect(state.winnerLabel, 'Bea');
  });
}
