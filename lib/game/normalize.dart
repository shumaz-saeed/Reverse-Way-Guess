String normalizeWord(String input) {
  return input.trim().toLowerCase();
}

bool isLetterWord(String input) {
  final word = normalizeWord(input);
  if (word.isEmpty) return false;
  for (final code in word.codeUnits) {
    if (code < 97 || code > 122) return false;
  }
  return true;
}
