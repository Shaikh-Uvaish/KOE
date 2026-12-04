import 'package:flutter_tts/flutter_tts.dart';

class TtsService {
  final FlutterTts _tts = FlutterTts();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    await _tts.setLanguage('en-US'); // English only
    await _tts.setPitch(1.0);
    _ready = true;
  }

  Future<void> speak(String text, {double rate = 0.45}) async {
    if (text.trim().isEmpty) return;
    await _init();
    await _tts.setSpeechRate(rate);
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() => _tts.stop();
}