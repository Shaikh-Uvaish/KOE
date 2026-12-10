import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../../../core/theme/app_colors.dart';
import '../data/sign_store.dart';
import '../domain/hand_features.dart';

final List<String> alphabet =
    List.generate(26, (i) => String.fromCharCode(65 + i));

const _burst = 5; // samples recorded per tap

class TeachSheet extends StatefulWidget {
  const TeachSheet({super.key, required this.hands});

  final ValueNotifier<List<Hand>> hands;

  @override
  State<TeachSheet> createState() => _TeachSheetState();
}

class _TeachSheetState extends State<TeachSheet> {
  final _store = SignStore();
  Map<String, List<List<double>>> _data = {};
  String? _busy;
  String _message = 'Tap a letter, then show its hand shape.';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await _store.load();
    if (mounted) setState(() => _data = data);
  }

  Future<void> _capture(String letter) async {
    setState(() {
      _busy = letter;
      _message = 'Get ready... recording $letter in 1.5 seconds';
    });
    await Future.delayed(const Duration(milliseconds: 1500));

    var saved = 0;
    for (var i = 0; i < _burst; i++) {
      final hands = widget.hands.value;
      if (hands.isNotEmpty) {
        final f = handFeatures(hands.first.landmarks);
        if (f.isNotEmpty) {
          _data.putIfAbsent(letter, () => []).add(f);
          saved++;
        }
      }
      if (mounted) {
        setState(() => _message = 'Recording $letter... $saved/$_burst');
      }
      await Future.delayed(const Duration(milliseconds: 500));
    }
    await _store.save(_data);
    if (!mounted) return;
    setState(() {
      _busy = null;
      _message = saved == 0
          ? 'No hand seen. Keep your hand in view and try again.'
          : 'Saved $saved samples for $letter.';
    });
  }

  Future<void> _clearAll() async {
    _data = {};
    await _store.save(_data);
    if (mounted) setState(() => _message = 'All samples deleted.');
  }

  Widget _tile(String letter) {
    final count = _data[letter]?.length ?? 0;
    final busy = _busy == letter;
    final ready = count >= 5;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _busy == null ? () => _capture(letter) : null,
      child: Container(
        decoration: BoxDecoration(
          color: busy ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ready
                ? AppColors.primary
                : AppColors.textSecondary.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              letter,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: busy ? AppColors.onPrimary : AppColors.text,
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                fontSize: 12,
                color: busy ? AppColors.onPrimary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Teach letters A-Z',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap a letter and hold its hand shape in view. It records 5 '
              'samples, so move your hand slightly while it records. Tap again '
              'for more (aim for 10 per letter). Use shapes that look '
              'different from each other. Mint border = 5 or more samples.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: GridView.count(
                crossAxisCount: 5,
                shrinkWrap: true,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: [for (final l in alphabet) _tile(l)],
              ),
            ),
            const SizedBox(height: 8),
            Text(_message, style: const TextStyle(color: AppColors.primary)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _busy == null ? _clearAll : null,
                child: const Text('Delete all samples'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}