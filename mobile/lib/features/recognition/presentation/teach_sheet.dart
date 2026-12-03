import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../../../core/theme/app_colors.dart';
import '../data/sign_store.dart';
import '../domain/hand_features.dart';

const teachWords = ['I', 'YOU', 'WANT', 'WATER', 'HELP'];

class TeachSheet extends StatefulWidget {
  const TeachSheet({super.key, required this.hands});

  final ValueNotifier<List<Hand>> hands;

  @override
  State<TeachSheet> createState() => _TeachSheetState();
}

class _TeachSheetState extends State<TeachSheet> {
  final _store = SignStore();
  Map<String, List<List<double>>> _data = {};
  String? _busyWord;
  String _message = 'Pick a word, tap Capture, then show the sign.';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _store.load();
    if (mounted) setState(() => _data = data);
  }

  Future<void> _capture(String word) async {
    setState(() {
      _busyWord = word;
      _message = 'Get ready... capturing $word in 2 seconds';
    });
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final hands = widget.hands.value;
    String message;
    if (hands.isEmpty) {
      message = 'No hand visible. Try again.';
    } else {
      final features = handFeatures(hands.first.landmarks);
      if (features.isEmpty) {
        message = 'Could not read the hand. Try again.';
      } else {
        _data.putIfAbsent(word, () => []).add(features);
        await _store.save(_data);
        message = 'Saved a sample for $word.';
      }
    }
    if (!mounted) return;
    setState(() {
      _busyWord = null;
      _message = message;
    });
  }

  Future<void> _clearAll() async {
    _data = {};
    await _store.save(_data);
    if (mounted) setState(() => _message = 'All samples deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Teach signs',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Record 5 or more samples per word. Move your hand slightly between samples.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            for (final word in teachWords)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            word,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${_data[word]?.length ?? 0} samples',
                            style: const TextStyle(
                                color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(120, 48),
                      ),
                      onPressed:
                          _busyWord == null ? () => _capture(word) : null,
                      child: Text(_busyWord == word ? 'Wait...' : 'Capture'),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Text(_message, style: const TextStyle(color: AppColors.primary)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _clearAll,
                child: const Text('Delete all samples'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}