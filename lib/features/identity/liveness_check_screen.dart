import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/liveness_sequence.dart';
import '../../core/providers.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import 'cover_camera_preview.dart';
import 'liveness_failed_screen.dart';
import 'review_submit_screen.dart';

class LivenessCheckScreen extends ConsumerStatefulWidget {
  const LivenessCheckScreen({
    super.key,
    required this.documentType,
    required this.documentSummary,
    required this.encryptedDocPath,
  });

  final DocumentType documentType;
  final String documentSummary;
  final String encryptedDocPath;

  @override
  ConsumerState<LivenessCheckScreen> createState() =>
      _LivenessCheckScreenState();
}

class _LivenessCheckScreenState extends ConsumerState<LivenessCheckScreen> {
  final LivenessSequenceController _sequenceController =
      LivenessSequenceController();
  late LivenessState _liveness;
  Timer? _poseTimer;
  Timer? _timeoutTimer;
  CameraController? _frontCamera;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _liveness = _sequenceController.createInitial();
    _initFrontCamera();
    _startTimers();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _announcePrompt(_liveness.currentStep.prompt);
    });
  }

  @override
  void dispose() {
    _poseTimer?.cancel();
    _timeoutTimer?.cancel();
    _frontCamera?.dispose();
    super.dispose();
  }

  Future<void> _initFrontCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) return;
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _frontCamera = controller);
    } catch (_) {
      // Simulator fallback: oval renders cleanly without live camera feed.
    }
  }

  void _startTimers() {
    _poseTimer?.cancel();
    _timeoutTimer?.cancel();

    _poseTimer = Timer.periodic(const Duration(milliseconds: 550), (_) {
      if (!mounted || _navigated) return;
      final prevIndex = _liveness.currentIndex;
      final simulateFail = ref
          .read(debugSettingsProvider)
          .simulateLivenessFailure;
      final next = _sequenceController.advanceHold(
        _liveness,
        delta: 0.34,
        simulateFailure: simulateFail,
      );
      setState(() => _liveness = next);

      if (next.outcome == LivenessOutcome.passed) {
        HapticFeedback.mediumImpact();
        _onLivenessPassed();
      } else if (next.outcome == LivenessOutcome.failed) {
        _onLivenessFailed(next.failureReason ?? 'Liveness check failed.');
      } else if (next.currentIndex != prevIndex) {
        HapticFeedback.lightImpact();
        _announcePrompt(next.currentStep.prompt);
      }
    });

    _timeoutTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _navigated) return;
      final next = _sequenceController.tickSecond(_liveness);
      setState(() => _liveness = next);
      if (next.outcome == LivenessOutcome.timedOut) {
        _onLivenessFailed(next.failureReason ?? 'Liveness check timed out.');
      }
    });
  }

  void _announcePrompt(String prompt) {
    final view = View.maybeOf(context);
    if (view != null) {
      SemanticsService.sendAnnouncement(view, prompt, TextDirection.ltr);
    }
  }

  Future<void> _onLivenessPassed() async {
    if (_navigated) return;
    _navigated = true;
    _poseTimer?.cancel();
    _timeoutTimer?.cancel();

    final selfieBytes = Uint8List.fromList(
      'SIMULATED_SELFIE_LIVENESS'.codeUnits,
    );
    final selfiePath = await ref
        .read(cryptoStorageProvider)
        .writeEncryptedBytes(
          fileName: 'selfie_liveness',
          plainBytes: selfieBytes,
        );
    if (!mounted) return;

    await Navigator.of(context).pushReplacement(
      WmPageRoute<void>(
        builder: (_) => ReviewSubmitScreen(
          documentType: widget.documentType,
          documentSummary: widget.documentSummary,
          encryptedDocPath: widget.encryptedDocPath,
          encryptedSelfiePath: selfiePath,
        ),
      ),
    );
  }

  Future<void> _onLivenessFailed(String reason) async {
    if (_navigated) return;
    _navigated = true;
    _poseTimer?.cancel();
    _timeoutTimer?.cancel();

    final retry = await Navigator.of(context).push<bool>(
      WmPageRoute<bool>(builder: (_) => LivenessFailedScreen(reason: reason)),
    );
    if (!mounted) return;

    if (retry == true) {
      setState(() {
        _navigated = false;
        _liveness = _sequenceController.createInitial();
      });
      _startTimers();
      _announcePrompt(_liveness.currentStep.prompt);
    } else {
      await ref.read(cryptoStorageProvider).purgeAll();
      if (mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Selfie check'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Cancel verification',
            icon: const Icon(Icons.close),
            onPressed: () async {
              await ref.read(cryptoStorageProvider).purgeAll();
              if (context.mounted) {
                Navigator.of(context).popUntil((route) => route.isFirst);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            children: [
              const WmStepIndicator(
                currentStep: 2,
                totalSteps: 3,
                stepLabel: 'Liveness',
              ),
              const Spacer(),
              WmLivenessOvalFrame(
                progress: _liveness.overallProgress,
                hasError:
                    _liveness.outcome == LivenessOutcome.failed ||
                    _liveness.outcome == LivenessOutcome.timedOut,
                preview:
                    _frontCamera != null && _frontCamera!.value.isInitialized
                    ? CoverCameraPreview(controller: _frontCamera!)
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.face_outlined,
                              size: 48,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(height: WmSpacing.xs),
                            Text(
                              'Front camera',
                              style: WmTypography.caption.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Semantics(
                liveRegion: true,
                child: Text(
                  _liveness.currentStep.prompt,
                  style: WmTypography.title.copyWith(color: colors.textPrimary),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                'Good light, no glasses or hat · ${_liveness.remainingSeconds}s',
                style: WmTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.lg),
              Wrap(
                spacing: WmSpacing.sm,
                runSpacing: WmSpacing.sm,
                alignment: WrapAlignment.center,
                children: List.generate(_liveness.steps.length, (index) {
                  final step = _liveness.steps[index];
                  return WmTipChip(
                    label: step.chipLabel,
                    isChecked: index < _liveness.currentIndex,
                    isActive: index == _liveness.currentIndex,
                  );
                }),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
