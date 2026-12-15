import 'dart:math';
import '../domain/models.dart';

enum LivenessOutcome { inProgress, passed, failed, timedOut }

class LivenessStep {
  const LivenessStep({
    required this.type,
    required this.prompt,
    required this.chipLabel,
  });

  final LivenessStepType type;
  final String prompt;
  final String chipLabel;
}

class LivenessState {
  const LivenessState({
    required this.steps,
    required this.currentIndex,
    required this.holdProgress,
    required this.remainingSeconds,
    required this.outcome,
    this.failureReason,
  });

  final List<LivenessStep> steps;
  final int currentIndex;
  final double holdProgress;
  final int remainingSeconds;
  final LivenessOutcome outcome;
  final String? failureReason;

  LivenessStep get currentStep =>
      steps[currentIndex.clamp(0, steps.length - 1)];

  double get overallProgress {
    if (outcome == LivenessOutcome.passed) return 1.0;
    if (steps.isEmpty) return 0.0;
    return ((currentIndex + holdProgress) / steps.length).clamp(0.0, 1.0);
  }

  LivenessState copyWith({
    List<LivenessStep>? steps,
    int? currentIndex,
    double? holdProgress,
    int? remainingSeconds,
    LivenessOutcome? outcome,
    String? failureReason,
  }) {
    return LivenessState(
      steps: steps ?? this.steps,
      currentIndex: currentIndex ?? this.currentIndex,
      holdProgress: holdProgress ?? this.holdProgress,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      outcome: outcome ?? this.outcome,
      failureReason: failureReason ?? this.failureReason,
    );
  }
}

/// Pure Dart state machine for the mocked liveness check sequence.
///
/// Generates a randomized order of 4 guided checks, tracks pose-hold progress,
/// enforces a per-session timeout, and supports deterministic failure testing.
class LivenessSequenceController {
  LivenessSequenceController({
    int? seed,
    this.timeoutSeconds = 30,
  }) : _random = Random(seed);

  final Random _random;
  final int timeoutSeconds;

  static const List<LivenessStep> _allSteps = [
    LivenessStep(
      type: LivenessStepType.lookStraight,
      prompt: 'Look straight into the camera',
      chipLabel: 'Look straight',
    ),
    LivenessStep(
      type: LivenessStepType.blink,
      prompt: 'Blink slowly twice',
      chipLabel: 'Blink',
    ),
    LivenessStep(
      type: LivenessStepType.turnLeft,
      prompt: 'Turn your head slowly to the left',
      chipLabel: 'Turn left',
    ),
    LivenessStep(
      type: LivenessStepType.turnRight,
      prompt: 'Turn your head slowly to the right',
      chipLabel: 'Turn right',
    ),
    LivenessStep(
      type: LivenessStepType.smile,
      prompt: 'Give a natural smile',
      chipLabel: 'Smile',
    ),
  ];

  LivenessState createInitial() {
    final pool = List<LivenessStep>.from(_allSteps)..shuffle(_random);
    final selected = pool.take(4).toList(growable: false);
    return LivenessState(
      steps: selected,
      currentIndex: 0,
      holdProgress: 0.0,
      remainingSeconds: timeoutSeconds,
      outcome: LivenessOutcome.inProgress,
    );
  }

  /// Advances the hold progress by [delta] (0.0 to 1.0).
  /// If [simulateFailure] is true and we reach completion of a step, transitions to failed.
  LivenessState advanceHold(
    LivenessState state, {
    double delta = 0.25,
    bool simulateFailure = false,
  }) {
    if (state.outcome != LivenessOutcome.inProgress) return state;

    final nextHold = state.holdProgress + delta;
    if (nextHold < 1.0) {
      return state.copyWith(holdProgress: nextHold);
    }

    if (simulateFailure) {
      return state.copyWith(
        holdProgress: 1.0,
        outcome: LivenessOutcome.failed,
        failureReason:
            'We could not confirm movement in good light. Remove glasses or hats and try again.',
      );
    }

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.steps.length) {
      return state.copyWith(
        holdProgress: 1.0,
        outcome: LivenessOutcome.passed,
      );
    }

    return state.copyWith(
      currentIndex: nextIndex,
      holdProgress: 0.0,
    );
  }

  /// Decrements the session timer by 1 second; transitions to [LivenessOutcome.timedOut] at 0.
  LivenessState tickSecond(LivenessState state) {
    if (state.outcome != LivenessOutcome.inProgress) return state;
    final nextSeconds = state.remainingSeconds - 1;
    if (nextSeconds <= 0) {
      return state.copyWith(
        remainingSeconds: 0,
        outcome: LivenessOutcome.timedOut,
        failureReason:
            'The liveness check timed out before all poses were completed.',
      );
    }
    return state.copyWith(remainingSeconds: nextSeconds);
  }
}
