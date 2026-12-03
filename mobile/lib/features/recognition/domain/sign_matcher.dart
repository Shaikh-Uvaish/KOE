import 'dart:math';

class MatchResult {
  const MatchResult({
    required this.word,
    required this.distance,
    required this.accepted,
  });

  final String word; // closest word
  final double distance; // lower = more similar
  final bool accepted; // close enough AND clearly better than the runner-up
}

/// Finds the saved word whose samples are closest to [features].
/// Returns null if nothing has been recorded yet.
MatchResult? matchSign(
  List<double> features,
  Map<String, List<List<double>>> samples, {
  double maxDistance = 0.18, // a first guess: tune it using the on-screen distance
  double minMargin = 0.03, // best match must beat the second best by this much
}) {
  final scores = <MapEntry<String, double>>[];

  samples.forEach((word, list) {
    double? best;
    for (final s in list) {
      if (s.length != features.length) continue;
      var sum = 0.0;
      for (var i = 0; i < s.length; i++) {
        final d = s[i] - features[i];
        sum += d * d;
      }
      final dist = sqrt(sum / features.length);
      if (best == null || dist < best) best = dist;
    }
    if (best != null) scores.add(MapEntry(word, best));
  });

  if (scores.isEmpty) return null;
  scores.sort((a, b) => a.value.compareTo(b.value));

  final best = scores.first;
  final margin =
      scores.length > 1 ? scores[1].value - best.value : double.infinity;

  return MatchResult(
    word: best.key,
    distance: best.value,
    accepted: best.value <= maxDistance && margin >= minMargin,
  );
}