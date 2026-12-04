import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/history_service.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';

class TranslationResultScreen extends StatefulWidget {
  const TranslationResultScreen({super.key, required this.words});

  final List<String> words;

  @override
  State<TranslationResultScreen> createState() =>
      _TranslationResultScreenState();
}

class _TranslationResultScreenState extends State<TranslationResultScreen> {
  final _api = SentenceApi();
  final _tts = TtsService();
  final _history = HistoryService();
  final _settings = AppSettings();
  final _controller = TextEditingController();
  bool _loading = true;
  bool _saved = false;
  String _source = '';

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    String sentence;
    String source;
    try {
      final r = await _api.generate(widget.words);
      sentence = r.sentence;
      source = r.usedFallback
          ? 'Basic sentence (AI not used)'
          : 'Written by ${r.provider}';
    } catch (_) {
      sentence = basicSentence(widget.words);
      source = 'Backend not reachable: basic sentence';
    }
    if (!mounted) return;
    _controller.text = sentence;
    setState(() {
      _loading = false;
      _source = source;
    });
    await _syncHistory();
    if (await _settings.autoSpeak() && mounted) {
      await _speak();
    }
  }

  // First call saves a new history entry, later calls update it.
  Future<void> _syncHistory() async {
    final text = _controller.text.trim();
    if (text.isEmpty || widget.words.isEmpty) return;
    if (_saved) {
      await _history.updateLatest(text);
    } else {
      await _history.add(HistoryEntry(
        words: widget.words,
        sentence: text,
        time: DateTime.now(),
      ));
      _saved = true;
    }
  }

  Future<void> _speak() async {
    final rate = await _settings.speechRate();
    await _tts.speak(_controller.text, rate: rate);
    await _syncHistory();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _controller.text));
    await _syncHistory();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Copied to clipboard')),
    );
  }

  @override
  void dispose() {
    _tts.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Translation')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Recognized words',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final w in widget.words)
                Chip(
                  label: Text(
                    w,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.onPrimary,
                    ),
                  ),
                  backgroundColor: AppColors.primary,
                  side: BorderSide.none,
                ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Sentence (tap to edit)',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextField(
                        controller: _controller,
                        maxLines: null,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _source,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _loading ? null : _speak,
            icon: const Icon(Icons.volume_up_rounded, size: 28),
            label: const Text('Speak'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _loading ? null : _copy,
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: _loading ? null : _generate,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Redo'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}