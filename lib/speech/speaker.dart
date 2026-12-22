import 'package:flutter_tts/flutter_tts.dart';

class Speaker {
  Speaker({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool available = true;
  List<String> voices = const [];

  Future<void> init({required double rate, String? voiceName}) async {
    try {
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(rate);
      await _tts.awaitSpeakCompletion(true);
      final raw = await _tts.getVoices;
      if (raw is List) {
        voices = raw
            .map((voice) {
              if (voice is Map && voice['name'] != null) {
                return voice['name'].toString();
              }
              return voice.toString();
            })
            .where((name) => name.toLowerCase().contains('en'))
            .toSet()
            .toList()
          ..sort();
      }
      if (voiceName != null && voiceName.isNotEmpty) {
        await _tts.setVoice({'name': voiceName, 'locale': 'en-US'});
      }
      available = true;
    } catch (_) {
      available = false;
    }
  }

  Future<void> apply({required double rate, String? voiceName}) async {
    if (!available) return;
    await _tts.setSpeechRate(rate);
    if (voiceName != null && voiceName.isNotEmpty) {
      await _tts.setVoice({'name': voiceName, 'locale': 'en-US'});
    }
  }

  Future<bool> speak(String text) async {
    if (!available) return false;
    try {
      await _tts.stop();
      final result = await _tts.speak(text);
      return result == 1 || result == true;
    } catch (_) {
      available = false;
      return false;
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
