import 'package:flutter/material.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

enum WmStatusKind {
  pending,
  paid,
  active,
  failed,
  cancelled,
  neutral,
}


class WmStatusChip extends StatelessWidget {
  const WmStatusChip({
    super.key,
    required this.label,
    required this.kind,
    this.leadingIcon,
  });

  final String label;
  final WmStatusKind kind;
  final IconData? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    final (bg, fg) = switch (kind) {
      WmStatusKind.pending => (
          colors.warningContainer,
          colors.onWarningContainer,
        ),
      WmStatusKind.paid || WmStatusKind.active => (
          colors.successContainer,
          colors.onSuccessContainer,
        ),
      WmStatusKind.failed => (
          colors.errorContainer,
          colors.onErrorContainer,
        ),
      WmStatusKind.cancelled || WmStatusKind.neutral => (
          colors.surfaceVariant,
          colors.textSecondary,
        ),
    };

    return Semantics(
      label: 'Status: $label',
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: WmSpacing.md,
          vertical: WmSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: WmRadius.pillBorder,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 14, color: fg),
              const SizedBox(width: WmSpacing.xs),
            ],
            Flexible(
              child: Text(
                label,
                style: WmTypography.caption.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w500,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
