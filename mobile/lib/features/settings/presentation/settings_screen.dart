import 'package:flutter/material.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = AppSettings();
  final _tts = TtsService();
  double _rate = 0.45;
  bool _auto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rate = await _settings.speechRate();
    final auto = await _settings.autoSpeak();
    if (mounted) {
      setState(() {
        _rate = rate;
        _auto = auto;
      });
    }
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _card(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Languages',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                SizedBox(height: 8),
                Text('Input: Indian Sign Language (limited vocabulary)',
                    style: TextStyle(color: AppColors.textSecondary)),
                SizedBox(height: 4),
                Text('Output: English only',
                    style: TextStyle(color: AppColors.textSecondary)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Speech speed',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                Slider(
                  value: _rate,
                  min: 0.2,
                  max: 0.8,
                  divisions: 6,
                  activeColor: AppColors.primary,
                  onChanged: (v) => setState(() => _rate = v),
                  onChangeEnd: _settings.setSpeechRate,
                ),
                OutlinedButton.icon(
                  onPressed: () =>
                      _tts.speak('Hello, this is how I sound.', rate: _rate),
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const Text('Test voice'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: AppColors.primary,
              title: const Text('Speak automatically',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Read each sentence aloud when it is ready'),
              value: _auto,
              onChanged: (v) {
                setState(() => _auto = v);
                _settings.setAutoSpeak(v);
              },
            ),
          ),
          const SizedBox(height: 12),
          _card(
            child: const Text(
              'Prototype: recognizes only the signs you teach it. '
              'It is not a complete Indian Sign Language translator.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      );
}