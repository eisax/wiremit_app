import 'package:flutter_test/flutter_test.dart';
import 'package:wiremit_app/core/liveness_sequence.dart';

void main() {
  group('LivenessSequenceController', () {
    test('completes full sequence and transitions to passed', () {
      final controller = LivenessSequenceController(
        seed: 42,
        timeoutSeconds: 20,
      );
      var state = controller.createInitial();

      expect(state.steps.length, 4);
      expect(state.outcome, LivenessOutcome.inProgress);

      // Advance 4 steps (each step completes when holdProgress reaches 1.0)
      for (var i = 0; i < 4; i++) {
        state = controller.advanceHold(state, delta: 0.5);
        state = controller.advanceHold(state, delta: 0.5);
      }

      expect(state.outcome, LivenessOutcome.passed);
      expect(state.overallProgress, 1.0);
    });

    test('transitions to timedOut when remainingSeconds reaches 0', () {
      final controller = LivenessSequenceController(seed: 7, timeoutSeconds: 3);
      var state = controller.createInitial();

      state = controller.tickSecond(state);
      expect(state.outcome, LivenessOutcome.inProgress);
      state = controller.tickSecond(state);
      expect(state.outcome, LivenessOutcome.inProgress);
      state = controller.tickSecond(state);

      expect(state.outcome, LivenessOutcome.timedOut);
      expect(state.remainingSeconds, 0);
      expect(state.failureReason, isNotNull);
    });

    test('transitions to failed when simulateFailure is true', () {
      final controller = LivenessSequenceController(seed: 9);
      var state = controller.createInitial();

      state = controller.advanceHold(state, delta: 1.0, simulateFailure: true);

      expect(state.outcome, LivenessOutcome.failed);
      expect(state.failureReason, isNotNull);
    });
  });
}
