import 'dart:convert';
import 'package:http/http.dart' as http;

class SentenceResult {
  const SentenceResult({
    required this.sentence,
    required this.provider,
    required this.usedFallback,
  });

  final String sentence;
  final String provider;
  final bool usedFallback;
}

class SentenceApi {
  // The Android emulator reaches your PC at 10.0.2.2.
  // On a real phone we will change this later.
  static const baseUrl = 'http://10.0.2.2:3000';

  Future<SentenceResult> generate(List<String> words) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/v1/sentence'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'words': words}),
        )
        .timeout(const Duration(seconds: 15));

    if (res.statusCode != 200) {
      throw Exception('Server error ${res.statusCode}');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    return SentenceResult(
      sentence: json['sentence'] as String,
      provider: json['provider'] as String? ?? 'unknown',
      usedFallback: json['usedFallback'] as bool? ?? false,
    );
  }
}

/// Used when the backend can't be reached. Never adds or changes words.
String basicSentence(List<String> words) {
  final text = words
      .map((w) => w.toLowerCase() == 'i' ? 'I' : w.toLowerCase())
      .join(' ')
      .replaceAll('-', ' ');
  if (text.isEmpty) return '';
  return '${text[0].toUpperCase()}${text.substring(1)}.';
}