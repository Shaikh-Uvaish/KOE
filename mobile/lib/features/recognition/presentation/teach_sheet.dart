import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../../../core/theme/app_colors.dart';
import '../data/sign_store.dart';
import '../domain/hand_features.dart';

// Shown the first time, before you add your own words.
const defaultWords = ['I', 'YOU', 'WANT', 'WATER', 'HELP'];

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
    if (data.isEmpty) {
      for (final w in defaultWords) {
        data[w] = [];
      }
    }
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

  Future<void> _addWord() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text('Add a word'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.characters,
          decoration: const InputDecoration(
            hintText: 'e.g. FOOD or THANK-YOU',
          ),
          onSubmitted: (v) => Navigator.pop(ctx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;

    final word = result.trim().toUpperCase().replaceAll(RegExp(r'\s+'), ' ');
    final valid = RegExp(r"^[A-Z][A-Z' -]{0,29}$").hasMatch(word);
    if (!valid) {
      setState(() => _message =
          'Use English letters only (spaces, hyphens and apostrophes are OK).');
      return;
    }
    if (_data.containsKey(word)) {
      setState(() => _message = '$word is already in the list.');
      return;
    }
    _data[word] = [];
    await _store.save(_data);
    if (!mounted) return;
    setState(() => _message = _data.length > 12
        ? 'Added $word. More than about 12 words makes mistakes more likely.'
        : 'Added $word. Now record a few samples.');
  }

  Future<void> _removeWord(String word) async {
    _data.remove(word);
    await _store.save(_data);
    if (mounted) setState(() => _message = 'Removed $word.');
  }

  Future<void> _clearSamples() async {
    for (final w in _data.keys) {
      _data[w] = [];
    }
    await _store.save(_data);
    if (mounted) setState(() => _message = 'All samples deleted. Words kept.');
  }

  @override
  Widget build(BuildContext context) {
    final words = _data.keys.toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Teach signs',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                TextButton.icon(
                  onPressed: _busyWord == null ? _addWord : null,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add word'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Record 5 or more samples per word. Move your hand slightly '
              'between samples. Use still hand shapes that look different '
              'from each other.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final word in words)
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
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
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
                              minimumSize: const Size(110, 48),
                            ),
                            onPressed: _busyWord == null
                                ? () => _capture(word)
                                : null,
                            child: Text(
                                _busyWord == word ? 'Wait...' : 'Capture'),
                          ),
                          IconButton(
                            tooltip: 'Remove word',
                            onPressed: _busyWord == null
                                ? () => _removeWord(word)
                                : null,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(_message, style: const TextStyle(color: AppColors.primary)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _clearSamples,
                child: const Text('Delete all samples'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}