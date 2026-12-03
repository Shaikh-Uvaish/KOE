import 'package:flutter/foundation.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../data/sign_store.dart';
import 'hand_features.dart';
import 'sign_matcher.dart';

class RecognitionStatus {
  const RecognitionStatus({
    this.handVisible = false,
    this.closest,
    this.distance,
    this.accepted = false,
    this.progress = 0,
  });

  final bool handVisible;
  final String? closest;
  final double? distance;
  final bool accepted;
  final double progress; // 0..1 how long the sign has been held
}

/// Turns a stream of hands into a list of recognized words.
class SignRecognizer {
  SignRecognizer({this.holdFrames = 10, this.releaseFrames = 12});

  final int holdFrames; // frames a sign must be held to count
  final int releaseFrames; // frames away before the same word can repeat

  final _store = SignStore();
  Map<String, List<List<double>>> _samples = {};

  final words = ValueNotifier<List<String>>([]);
  final status = ValueNotifier<RecognitionStatus>(const RecognitionStatus());

  String? _candidate;
  int _streak = 0;
  String? _lastAdded;
  int _awayFrames = 0;
  int _noHandFrames = 0;

  Future<void> reload() async {
    _samples = await _store.load();
  }

  void update(List<Hand> hands) {
    if (hands.isEmpty) {
      _noHandFrames++;
      status.value = const RecognitionStatus();
      if (_noHandFrames >= releaseFrames) {
        _lastAdded = null;
        _candidate = null;
        _streak = 0;
        _awayFrames = 0;
      }
      return;
    }
    _noHandFrames = 0;

    final features = handFeatures(hands.first.landmarks);
    if (features.isEmpty) return;

    final result = matchSign(features, _samples);
    if (result == null) {
      status.value = const RecognitionStatus(handVisible: true);
      return;
    }

    if (!result.accepted) {
      _candidate = null;
      _streak = 0;
      _awayFrames++;
      if (_awayFrames >= releaseFrames) _lastAdded = null;
      status.value = RecognitionStatus(
        handVisible: true,
        closest: result.word,
        distance: result.distance,
      );
      return;
    }

    // Same word as the one just added: wait until the hand changes.
    if (result.word == _lastAdded) {
      _awayFrames = 0;
      status.value = RecognitionStatus(
        handVisible: true,
        closest: result.word,
        distance: result.distance,
        accepted: true,
        progress: 1,
      );
      return;
    }

    _awayFrames++;
    if (result.word == _candidate) {
      _streak++;
    } else {
      _candidate = result.word;
      _streak = 1;
    }

    if (_streak >= holdFrames) {
      words.value = [...words.value, result.word];
      _lastAdded = result.word;
      _awayFrames = 0;
    }

    status.value = RecognitionStatus(
      handVisible: true,
      closest: result.word,
      distance: result.distance,
      accepted: true,
      progress: (_streak / holdFrames).clamp(0.0, 1.0),
    );
  }

  void undo() {
    if (words.value.isEmpty) return;
    words.value = words.value.sublist(0, words.value.length - 1);
    _lastAdded = null;
  }

  void clear() {
    words.value = [];
    _lastAdded = null;
  }

  void dispose() {
    words.dispose();
    status.dispose();
  }
}