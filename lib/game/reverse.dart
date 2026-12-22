import 'normalize.dart';

String reverseWord(String input) {
  return normalizeWord(input).split('').reversed.join();
}

bool isPalindrome(String input) {
  final word = normalizeWord(input);
  return word.isNotEmpty && word == reverseWord(word);
}
