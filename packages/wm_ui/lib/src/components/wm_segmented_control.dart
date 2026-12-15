import 'package:flutter/material.dart';

import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

class WmSegmentedControl<T> extends StatelessWidget {
  const WmSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.labelBuilder,
    required this.onChanged,
  });

  final List<T> options;
  final T selected;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final motionDuration = WmMotion.durationOf(context);

    return Container(
      padding: const EdgeInsets.all(WmSpacing.xs),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: WmRadius.pillBorder,
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Semantics(
                button: true,
                selected: option == selected,
                label: labelBuilder(option),
                child: GestureDetector(
                  onTap: () => onChanged(option),
                  child: AnimatedContainer(
                    duration: motionDuration,
                    curve: WmMotion.curve,
                    constraints: const BoxConstraints(
                      minHeight: WmSpacing.minTouchTarget - WmSpacing.sm,
                    ),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(
                      horizontal: WmSpacing.sm,
                      vertical: WmSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: option == selected
                          ? colors.textPrimary
                          : Colors.transparent,
                      borderRadius: WmRadius.pillBorder,
                    ),
                    child: Text(
                      labelBuilder(option),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: WmTypography.caption.copyWith(
                        color: option == selected
                            ? colors.surface
                            : colors.textSecondary,
                        fontWeight: option == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
