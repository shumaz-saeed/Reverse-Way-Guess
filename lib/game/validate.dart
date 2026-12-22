import 'normalize.dart';
import 'reverse.dart';

enum WordIssue {
  empty,
  tooShort,
  tooLong,
  badCharacters,
  notInDictionary,
  palindrome,
  alreadyUsed,
}

class WordCheck {
  const WordCheck.ok(this.word) : issue = null;
  const WordCheck.bad(this.issue) : word = null;

  final String? word;
  final WordIssue? issue;

  bool get isOk => issue == null;
}

String issueMessage(WordIssue issue) {
  switch (issue) {
    case WordIssue.empty:
      return 'Type or say one word, then tap Lock word.';
    case WordIssue.tooShort:
      return 'Use at least 3 letters.';
    case WordIssue.tooLong:
      return 'Use at most 12 letters.';
    case WordIssue.badCharacters:
      return 'Use English letters only. No spaces, hyphens, or numbers.';
    case WordIssue.notInDictionary:
      return 'That word is not in the offline dictionary. Try another word.';
    case WordIssue.palindrome:
      return 'Palindromes give the answer away. Pick a different word.';
    case WordIssue.alreadyUsed:
      return 'That word was already used in this match. Pick another.';
  }
}

WordCheck validateSetterWord(
  String raw, {
  required Set<String> dictionary,
  required Set<String> usedWords,
}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return const WordCheck.bad(WordIssue.empty);
  if (!isLetterWord(trimmed)) {
    return const WordCheck.bad(WordIssue.badCharacters);
  }
  final word = normalizeWord(trimmed);
  if (word.length < 3) return const WordCheck.bad(WordIssue.tooShort);
  if (word.length > 12) return const WordCheck.bad(WordIssue.tooLong);
  if (isPalindrome(word)) return const WordCheck.bad(WordIssue.palindrome);
  if (!dictionary.contains(word)) {
    return const WordCheck.bad(WordIssue.notInDictionary);
  }
  if (usedWords.contains(word)) {
    return const WordCheck.bad(WordIssue.alreadyUsed);
  }
  return WordCheck.ok(word);
}

bool guessesMatch(String guess, String original) {
  return normalizeWord(guess) == normalizeWord(original);
}
