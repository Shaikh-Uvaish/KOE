import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    _tts.setErrorHandler((msg) => debugPrint('TTS error: $msg'));
    try {
      debugPrint('TTS engines: ${await _tts.getEngines}');
      debugPrint('TTS languages: ${await _tts.getLanguages}');
      debugPrint(
          'TTS en-US available: ${await _tts.isLanguageAvailable('en-US')}');
      final result = await _tts.setLanguage('en-US'); // English only
      debugPrint('TTS setLanguage result: $result');
    } catch (e) {
      debugPrint('TTS init error: $e');
    }
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _ready = true;
  }

  Future<void> speak(String text, {double rate = 0.45}) async {
    if (text.trim().isEmpty) return;
    await _init();
    await _tts.setSpeechRate(rate);
    await _tts.stop();
    final result = await _tts.speak(text);
    debugPrint('TTS speak result: $result (1 means started)');
  }

  Future<void> stop() => _tts.stop();
}