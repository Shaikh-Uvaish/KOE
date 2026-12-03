import 'package:flutter/material.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../../../core/theme/app_colors.dart';

// Pairs of landmark indexes that form the hand skeleton.
const _connections = <List<int>>[
  [0, 1], [1, 2], [2, 3], [3, 4],
  [0, 5], [5, 6], [6, 7], [7, 8],
  [5, 9], [9, 10], [10, 11], [11, 12],
  [9, 13], [13, 14], [14, 15], [15, 16],
  [13, 17], [17, 18], [18, 19], [19, 20],
  [0, 17],
];

class HandPainter extends CustomPainter {
  HandPainter({required this.hands, required this.mirror});

  final List<Hand> hands;
  final bool mirror; // front camera preview is mirrored

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.8)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = Colors.white;

    for (final hand in hands) {
      final points = hand.landmarks.map((l) {
        final x = mirror ? 1 - l.x : l.x;
        return Offset(x * size.width, l.y * size.height);
      }).toList();
      if (points.length < 21) continue;

      for (final c in _connections) {
        canvas.drawLine(points[c[0]], points[c[1]], line);
      }
      for (final p in points) {
        canvas.drawCircle(p, 5, dot);
      }
    }
  }

  @override
  bool shouldRepaint(HandPainter old) => old.hands != hands;
}