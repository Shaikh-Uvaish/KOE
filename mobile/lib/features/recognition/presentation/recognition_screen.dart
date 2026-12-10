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
    int? _rotation; // null = use the camera's own value
  bool? _mirror; // null = automatic
  int _sensor = 0;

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
            _sensor = camera.sensorOrientation;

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
          plugin.processFrame(image, _rotation ?? camera.sensorOrientation);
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

  void _translate() {
    if (_recognizer.spelling.value) _recognizer.completeWord();
    final words = List<String>.from(_recognizer.words.value);
    if (words.isEmpty) return;
    context.push('/result', extra: words);
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
            appBar: AppBar(
        title: const Text('Live Recognition'),
        actions: [
          TextButton(
            onPressed: () => setState(() {
              const options = <int?>[null, 0, 90, 180, 270];
              _rotation =
                  options[(options.indexOf(_rotation) + 1) % options.length];
            }),
            child: Text('rot: ${_rotation ?? 'auto($_sensor)'}'),
          ),
          TextButton(
            onPressed: () => setState(() =>
                _mirror = _mirror == null ? false : (_mirror! ? null : true)),
            child: Text('mirror: ${_mirror ?? 'auto'}'),
          ),
        ],
      ),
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
            const SizedBox(height: 10),
            _textBox(),
            const SizedBox(height: 10),
            _statusChip(),
            const SizedBox(height: 2),
            _debugLine(),
            const SizedBox(height: 6),
            _wordControls(),
            const SizedBox(height: 8),
            _editControls(),
            const SizedBox(height: 8),
            _translateButton(),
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
        child: CameraPreview(
          controller,
          // The skeleton is drawn inside the preview, so it matches the image.
          child: ValueListenableBuilder<List<Hand>>(
            valueListenable: _hands,
            builder: (context, hands, _) => CustomPaint(
              size: Size.infinite,
              painter: HandPainter(hands: hands, mirror: _mirror ?? isFront),
            ),
          ),
        ),
      ),
    );
  }

  Widget _textBox() {
    return ListenableBuilder(
      listenable: Listenable.merge(
          [_recognizer.words, _recognizer.current, _recognizer.spelling]),
      builder: (context, _) {
        final words = _recognizer.words.value;
        final current = _recognizer.current.value;
        final spelling = _recognizer.spelling.value;
        final empty = words.isEmpty && !spelling;
        return Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 64, maxHeight: 130),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: spelling
                ? Border.all(color: AppColors.primary, width: 2)
                : null,
          ),
          child: empty
              ? const Text(
                  'Tap "Start word", then show letters one by one',
                  style: TextStyle(color: AppColors.textSecondary),
                )
              : SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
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
                      if (spelling)
                        Text(
                          '$current _',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2,
                          ),
                        ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _statusChip() {
    return ValueListenableBuilder<bool>(
      valueListenable: _recognizer.spelling,
      builder: (context, spelling, _) {
        return ValueListenableBuilder<RecognitionStatus>(
          valueListenable: _recognizer.status,
          builder: (context, s, _) {
            final String text;
            if (!s.handVisible) {
              text = 'Show your hand to the camera';
            } else if (s.accepted && s.closest != null) {
              text = spelling ? s.closest! : '${s.closest!} (preview)';
            } else {
              text = 'Hand detected';
            }
            final active = s.accepted;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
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
                      color: active
                          ? AppColors.onPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
                  if (active && spelling && s.progress < 1) ...[
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: s.progress,
                      color: AppColors.onPrimary,
                      backgroundColor:
                          AppColors.onPrimary.withValues(alpha: 0.2),
                      minHeight: 4,
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Tuning aid: closest letter and how far away it is (lower = better).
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

  // The two main buttons: start a word, complete a word.
  Widget _wordControls() {
    return ValueListenableBuilder<bool>(
      valueListenable: _recognizer.spelling,
      builder: (context, spelling, _) {
        final style = ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        );
        return Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                style: style,
                onPressed: spelling ? null : _recognizer.startWord,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start word'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                style: style,
                onPressed: spelling ? _recognizer.completeWord : null,
                icon: const Icon(Icons.check_rounded),
                label: const Text('Complete word'),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _editControls() {
    return Row(
      children: [
        Expanded(
          child: ValueListenableBuilder<bool>(
            valueListenable: _recognizer.spelling,
            builder: (context, spelling, _) => OutlinedButton.icon(
              onPressed: spelling ? _recognizer.addSpace : null,
              icon: const Icon(Icons.space_bar_rounded),
              label: const Text('Space'),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => showModalBottomSheet(
              context: context,
              backgroundColor: AppColors.card,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => TeachSheet(hands: _hands),
            ).then((_) => _recognizer.reload()),
            icon: const Icon(Icons.school_rounded),
            label: const Text('Teach'),
          ),
        ),
        IconButton(
          tooltip: 'Delete last letter or word',
          onPressed: _recognizer.backspace,
          icon: const Icon(Icons.backspace_outlined),
        ),
        IconButton(
          tooltip: 'Clear everything',
          onPressed: _recognizer.clear,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }

  Widget _translateButton() {
    return ListenableBuilder(
      listenable: Listenable.merge([_recognizer.words, _recognizer.current]),
      builder: (context, _) {
        final has = _recognizer.words.value.isNotEmpty ||
            _recognizer.current.value.trim().isNotEmpty;
        return ElevatedButton(
          onPressed: has ? _translate : null,
          child: const Text('Translate'),
        );
      },
    );
  }
}