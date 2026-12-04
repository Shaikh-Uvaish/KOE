import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  HistoryEntry({
    required this.words,
    required this.sentence,
    required this.time,
  });

  final List<String> words;
  final String sentence;
  final DateTime time;

  Map<String, dynamic> toJson() => {
        'words': words,
        'sentence': sentence,
        'time': time.toIso8601String(),
      };

  factory HistoryEntry.fromJson(Map<String, dynamic> j) => HistoryEntry(
        words: (j['words'] as List).cast<String>(),
        sentence: j['sentence'] as String,
        time: DateTime.parse(j['time'] as String),
      );
}

class HistoryService {
  static const _key = 'history_v1';
  static const _max = 50;

  Future<List<HistoryEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List;
      return list
          .map((e) => HistoryEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _save(List<HistoryEntry> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(items.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> add(HistoryEntry entry) async {
    final items = await load();
    items.insert(0, entry);
    await _save(items.take(_max).toList());
  }

  Future<void> updateLatest(String sentence) async {
    final items = await load();
    if (items.isEmpty) return;
    final first = items.first;
    items[0] = HistoryEntry(
      words: first.words,
      sentence: sentence,
      time: first.time,
    );
    await _save(items);
  }

  Future<void> remove(int index) async {
    final items = await load();
    if (index < 0 || index >= items.length) return;
    items.removeAt(index);
    await _save(items);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}