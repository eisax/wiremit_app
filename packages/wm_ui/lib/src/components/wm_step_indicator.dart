import 'package:flutter/material.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

class WmStepIndicator extends StatelessWidget {
  const WmStepIndicator({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.stepLabel,
  });

  final int currentStep;
  final int totalSteps;
  final String stepLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final motionDuration = WmMotion.durationOf(context);

    return Semantics(
      label: 'Step $currentStep of $totalSteps: $stepLabel',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(totalSteps, (index) {
              final stepNum = index + 1;
              final isCompleted = stepNum < currentStep;
              final isCurrent = stepNum == currentStep;
              final color = isCompleted
                  ? colors.primary
                  : isCurrent
                      ? colors.textPrimary
                      : colors.border;

              return Expanded(
                child: AnimatedContainer(
                  duration: motionDuration,
                  curve: WmMotion.curve,
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < totalSteps - 1 ? WmSpacing.sm : 0,
                  ),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: WmRadius.pillBorder,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: WmSpacing.sm),
          Text(
            'Step $currentStep of $totalSteps: $stepLabel',
            style: WmTypography.caption.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
