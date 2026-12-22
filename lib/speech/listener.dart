import 'package:speech_to_text/speech_to_text.dart';

enum ListenStatus { idle, listening, unavailable, denied }

class VoiceListener {
  VoiceListener({SpeechToText? speech}) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;
  ListenStatus status = ListenStatus.idle;
  String transcript = '';
  String? message;

  Future<bool> prepare() async {
    try {
      final ready = await _speech.initialize(
        onError: (error) {
          message = error.errorMsg;
          status = ListenStatus.unavailable;
        },
      );
      if (!ready) {
        final allowed = await _speech.hasPermission;
        status = allowed ? ListenStatus.unavailable : ListenStatus.denied;
        message = status == ListenStatus.denied
            ? 'Microphone permission was denied. Type instead.'
            : 'On-device speech recognition is unavailable. Type instead.';
        return false;
      }
      status = ListenStatus.idle;
      message = null;
      return true;
    } catch (_) {
      status = ListenStatus.unavailable;
      message = 'On-device speech recognition is unavailable. Type instead.';
      return false;
    }
  }

  Future<void> start() async {
    final ready = await prepare();
    if (!ready) return;
    transcript = '';
    status = ListenStatus.listening;
    await _speech.listen(
      onResult: (result) {
        transcript = result.recognizedWords.trim();
      },
      listenOptions: SpeechListenOptions(
        onDevice: true,
        partialResults: true,
        cancelOnError: true,
        listenMode: ListenMode.confirmation,
      ),
    );
  }

  Future<String> stop() async {
    await _speech.stop();
    status = ListenStatus.idle;
    return transcript.trim();
  }
}

String firstSpokenWord(String transcript) {
  final cleaned = transcript.trim();
  if (cleaned.isEmpty) return '';
  final parts = cleaned.split(RegExp(r'\s+'));
  return parts.first.replaceAll(RegExp(r'[^A-Za-z]'), '');
}
