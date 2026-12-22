import 'dart:math';

import 'package:flutter/services.dart';

import '../game/reverse.dart';

class Dictionary {
  Dictionary({
    required this.words,
    required this.common,
  });

  final Set<String> words;
  final List<String> common;

  bool contains(String word) => words.contains(word);

  String drawSoloWord([Random? random]) {
    if (common.isEmpty) {
      throw StateError('The solo word list is empty.');
    }
    final rng = random ?? Random();
    return common[rng.nextInt(common.length)];
  }

  static Future<Dictionary> load() async {
    final wordsRaw = await rootBundle.loadString('assets/dictionary/words.txt');
    final commonRaw = await rootBundle.loadString('assets/dictionary/common.txt');
    final words = _parse(wordsRaw);
    final common = _parse(commonRaw)
        .where((word) => words.contains(word) && !isPalindrome(word))
        .toList(growable: false);
    if (words.isEmpty) {
      throw StateError('The dictionary file is empty.');
    }
    return Dictionary(words: words, common: common);
  }

  static Set<String> _parse(String raw) {
    return raw
        .split('\n')
        .map((line) => line.trim().toLowerCase())
        .where((line) => line.isNotEmpty)
        .toSet();
  }
}
