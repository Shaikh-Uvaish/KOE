import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  static const _rateKey = 'speech_rate';
  static const _autoKey = 'auto_speak';

  Future<double> speechRate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_rateKey) ?? 0.45;
  }

  Future<void> setSpeechRate(double v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_rateKey, v);
  }

  Future<bool> autoSpeak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_autoKey) ?? false;
  }

  Future<void> setAutoSpeak(bool v) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_autoKey, v);
  }
}