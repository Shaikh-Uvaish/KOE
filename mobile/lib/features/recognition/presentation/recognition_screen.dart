import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_landmarker/hand_landmarker.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/sign_recognizer.dart';
import 'hand_painter.dart';
import 'teach_sheet.dart';

class RecognitionScreen extends StatefulWidget {
  const RecognitionScreen({super.key});

  @override
  State<RecognitionScreen> createState() => _RecognitionScreenState();
}

class _RecognitionScreenState extends State<RecognitionScreen> {
  CameraController? _controller;
  HandLandmarkerPlugin? _plugin;
  StreamSubscription<List<Hand>>? _sub;
  final ValueNotifier<List<Hand>> _hands = ValueNotifier(const []);
  final SignRecognizer _recognizer = SignRecognizer();
  String? _error;

  @override
  void initState() {
    super.initState();
    _recognizer.reload();
    _start();
  }

  Future<void> _start() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'No camera found on this device.');
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();

      final plugin = HandLandmarkerPlugin.create(
        numHands: 2,
        minHandDetectionConfidence: 0.6,
        delegate: HandLandmarkerDelegate.cpu, // CPU is safest on emulators
      );
      final sub = plugin.landmarkStream.listen((hands) {
        _hands.value = hands;
        _recognizer.update(hands);
      });

      await controller.startImageStream((image) {
        try {
          plugin.processFrame(image, camera.sensorOrientation);
        } catch (e) {
          debugPrint('processFrame error: $e');
        }
      });

      if (!mounted) {
        await controller.stopImageStream();
        await controller.dispose();
        await sub.cancel();
        plugin.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _plugin = plugin;
        _sub = sub;
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not start camera: $e');
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null && controller.value.isStreamingImages) {
      controller.stopImageStream();
    }
    _sub?.cancel();
    controller?.dispose();
    _plugin?.dispose();
    _hands.dispose();
    _recognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      appBar: AppBar(title: const Text('Live Recognition')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: double.infinity,
                  color: AppColors.card,
                  child: _error != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      : controller == null
                          ? const Center(
                              child: CircularProgressIndicator(
                                  color: AppColors.primary),
                            )
                          : _preview(controller),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _wordsRow(),
            const SizedBox(height: 12),
            _statusChip(),
            const SizedBox(height: 4),
            _debugLine(),
            const SizedBox(height: 8),
            ValueListenableBuilder<List<String>>(
              valueListenable: _recognizer.words,
              builder: (context, words, _) => ElevatedButton(
                onPressed: words.isEmpty
                    ? null
                    : () => context.push(
                          '/result',
                          extra: List<String>.from(words),
                        ),
                child: const Text('Translate'),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: AppColors.card,
                      isScrollControlled: true,
                      builder: (_) => TeachSheet(hands: _hands),
                    ).then((_) => _recognizer.reload()),
                    icon: const Icon(Icons.school_rounded),
                    label: const Text('Teach signs'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Undo last word',
                  onPressed: _recognizer.undo,
                  icon: const Icon(Icons.undo_rounded),
                ),
                IconButton(
                  tooltip: 'Clear words',
                  onPressed: _recognizer.clear,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(CameraController controller) {
    final size = controller.value.previewSize!;
    final isFront =
        controller.description.lensDirection == CameraLensDirection.front;
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: size.height,
        height: size.width,
        child: Stack(
          children: [
            CameraPreview(controller),
            Positioned.fill(
              child: ValueListenableBuilder<List<Hand>>(
                valueListenable: _hands,
                builder: (context, hands, _) => CustomPaint(
                  painter: HandPainter(hands: hands, mirror: isFront),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _wordsRow() {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _recognizer.words,
      builder: (context, words, _) {
        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: words.isEmpty
              ? const Text(
                  'Recognized words will appear here',
                  style: TextStyle(color: AppColors.textSecondary),
                )
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final w in words)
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
        );
      },
    );
  }

  Widget _statusChip() {
    return ValueListenableBuilder<RecognitionStatus>(
      valueListenable: _recognizer.status,
      builder: (context, s, _) {
        final String text;
        if (!s.handVisible) {
          text = 'Show your hand to the camera';
        } else if (s.accepted && s.closest != null) {
          text = s.closest!;
        } else {
          text = 'Hand detected';
        }
        final active = s.accepted;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.card,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.onPrimary : AppColors.textSecondary,
                ),
              ),
              if (active && s.progress < 1) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: s.progress,
                  color: AppColors.onPrimary,
                  backgroundColor: AppColors.onPrimary.withValues(alpha: 0.2),
                  minHeight: 4,
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  // Temporary tuning aid: shows the closest word and how far away it is.
  Widget _debugLine() {
    return ValueListenableBuilder<RecognitionStatus>(
      valueListenable: _recognizer.status,
      builder: (context, s, _) {
        final text = s.closest == null
            ? ' '
            : 'closest: ${s.closest}  distance: ${s.distance!.toStringAsFixed(2)}';
        return Text(
          text,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        );
      },
    );
  }
}