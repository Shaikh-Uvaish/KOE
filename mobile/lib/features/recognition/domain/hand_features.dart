import 'dart:math';
import 'package:hand_landmarker/hand_landmarker.dart';

// Palm, thumb and fingertip points used to describe a hand shape.
const _points = [0, 2, 4, 5, 8, 9, 12, 13, 16, 17, 20];

/// Turns 21 landmarks into numbers that stay the same when the hand moves,
/// rotates, is mirrored, or is closer/farther from the camera.
/// Returns an empty list if the hand can't be read.
List<double> handFeatures(List<Landmark> lm) {
  if (lm.length < 21) return const [];

  double dist(int a, int b) {
    final dx = lm[a].x - lm[b].x;
    final dy = lm[a].y - lm[b].y;
    return sqrt(dx * dx + dy * dy);
  }

  final scale = dist(0, 9); // wrist to middle-finger base = palm size
  if (scale < 1e-6) return const [];

  final features = <double>[];
  for (var i = 0; i < _points.length; i++) {
    for (var j = i + 1; j < _points.length; j++) {
      features.add(dist(_points[i], _points[j]) / scale);
    }
  }
  return features;
}