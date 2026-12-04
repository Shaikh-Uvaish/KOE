import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/history_service.dart';
import '../../../core/theme/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _history = HistoryService();
  late Future<List<HistoryEntry>> _recent;

  @override
  void initState() {
    super.initState();
    _recent = _history.load();
  }

  Future<void> _open(String path) async {
    await context.push(path);
    if (mounted) setState(() => _recent = _history.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign Language AI'),
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => _open('/history'),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _open('/settings'),
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Sign to speech',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Show a sign you have taught the app. It becomes an English sentence, spoken aloud.',
            style: TextStyle(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _open('/recognition'),
            icon: const Icon(Icons.videocam_rounded, size: 28),
            label: const Text('Start Translation'),
          ),
          const SizedBox(height: 32),
          const Text(
            'Recent translations',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          FutureBuilder<List<HistoryEntry>>(
            future: _recent,
            builder: (context, snap) {
              final items = (snap.data ?? []).take(3).toList();
              if (items.isEmpty) {
                return const Text(
                  'Nothing yet. Start a translation.',
                  style: TextStyle(color: AppColors.textSecondary),
                );
              }
              return Column(
                children: [
                  for (final e in items)
                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.sentence,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            e.words.join(' + '),
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Prototype with a limited, self-taught vocabulary. Not a complete ISL translator.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}