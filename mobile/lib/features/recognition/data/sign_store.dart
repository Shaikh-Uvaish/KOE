import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Saves recorded sign samples on the phone: word -> list of feature lists.
class SignStore {
  static const _key = 'letter_samples_v1';

  Future<Map<String, List<List<double>>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (word, samples) => MapEntry(
        word,
        (samples as List)
            .map((s) =>
                (s as List).map((v) => (v as num).toDouble()).toList())
            .toList(),
      ),
    );
  }

  Future<void> save(Map<String, List<List<double>>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data));
  }
}