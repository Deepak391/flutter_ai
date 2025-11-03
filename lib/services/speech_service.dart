import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _speechEnabled = false;

  Future<void> initialize() async {
    _speechEnabled = await _speech.initialize();
    await _tts.setLanguage('en-US');
    await _tts.setSpeechRate(0.5);
    await _tts.setVolume(5.0);
    await _tts.setPitch(1.0);
  }

  Future<String?> startListening() async {
    if (!_speechEnabled) {
      await initialize();
    }

    if (!_speechEnabled) return null;

    String recognizedText = '';

    await _speech.listen(
      onResult: (result) {
        recognizedText = result.recognizedWords;
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
    );

    await Future.delayed(const Duration(seconds: 3));
    await _speech.stop();

    return recognizedText.isNotEmpty ? recognizedText : null;
  }

  Future<void> speak(String text) async {
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _speech.stop();
    await _tts.stop();
  }

  bool get isListening => _speech.isListening;
}
