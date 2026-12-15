import 'package:flutter/material.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';
import 'wm_status_chip.dart';

/// Activity or summary list row resilient to 200% text scaling and 360dp widths.
class WmListRow extends StatelessWidget {
  const WmListRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.leadingText,
    this.leadingIcon,
    this.leadingWidget,
    this.trailingAmount,
    this.statusLabel,
    this.statusKind,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String? leadingText;
  final IconData? leadingIcon;
  final Widget? leadingWidget;
  final String? trailingAmount;
  final String? statusLabel;
  final WmStatusKind? statusKind;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    return InkWell(
      onTap: onTap,
      borderRadius: WmRadius.cardBorder,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: WmSpacing.minTouchTarget),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: WmSpacing.md,
            horizontal: WmSpacing.xs,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  shape: BoxShape.circle,
                ),
                child: leadingWidget ??
                    (leadingIcon != null
                        ? Icon(leadingIcon, size: 22, color: colors.textPrimary)
                        : Text(
                            leadingText ?? '',
                            style: WmTypography.caption.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          )),
              ),
              const SizedBox(width: WmSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: WmTypography.body.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: WmTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailingAmount != null || statusLabel != null) ...[
                const SizedBox(width: WmSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (trailingAmount != null)
                      Text(
                        trailingAmount!,
                        style: WmTypography.body.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    if (statusLabel != null && statusKind != null) ...[
                      const SizedBox(height: WmSpacing.xs),
                      WmStatusChip(label: statusLabel!, kind: statusKind!),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
