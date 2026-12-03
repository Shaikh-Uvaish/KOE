import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Language AI')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Home (placeholder)',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'Recognition is not built yet.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () => context.push('/recognition'),
              child: const Text('Start Translation'),
            ),
          ],
        ),
      ),
    );
  }
}