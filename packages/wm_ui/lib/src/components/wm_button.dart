// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

enum WmButtonVariant { primary, secondary, text }

class WmButton extends StatelessWidget {
  const WmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = WmButtonVariant.primary,
    this.isLoading = false,
    this.leadingIcon,
    this.fullWidth = true,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final WmButtonVariant variant;
  final bool isLoading;
  final IconData? leadingIcon;
  final bool fullWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final effectiveOnPressed = isLoading ? null : onPressed;
    final motionDuration = WmMotion.durationOf(context);

    final Widget child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                variant == WmButtonVariant.primary
                    ? colors.onPrimary
                    : colors.primary,
              ),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 20),
                const SizedBox(width: WmSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  style: WmTypography.button,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.visible,
                ),
              ),
            ],
          );

    final minSize = Size(
      fullWidth ? double.infinity : WmSpacing.minTouchTarget,
      variant == WmButtonVariant.text
          ? WmSpacing.minTouchTarget
          : WmSpacing.buttonHeight,
    );

    final Widget button = switch (variant) {
      WmButtonVariant.primary => FilledButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(minSize),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(
                horizontal: WmSpacing.xl,
                vertical: WmSpacing.md,
              ),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: WmRadius.pillBorder),
            ),
            animationDuration: motionDuration,
            backgroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.surfaceVariant;
              }
              if (states.contains(WidgetState.pressed)) {
                return colors.primaryPressed;
              }
              return colors.primary;
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.textSecondary;
              }
              return colors.onPrimary;
            }),
          ),
          child: child,
        ),
      WmButtonVariant.secondary => OutlinedButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(minSize),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(
                horizontal: WmSpacing.xl,
                vertical: WmSpacing.md,
              ),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: WmRadius.pillBorder),
            ),
            animationDuration: motionDuration,
            side: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return BorderSide(color: colors.border.withValues(alpha: 0.5));
              }
              return BorderSide(color: colors.border, width: 1.5);
            }),
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.textSecondary;
              }
              return colors.textPrimary;
            }),
          ),
          child: child,
        ),
      WmButtonVariant.text => TextButton(
          onPressed: effectiveOnPressed,
          style: ButtonStyle(
            minimumSize: WidgetStateProperty.all(minSize),
            padding: WidgetStateProperty.all(
              const EdgeInsets.symmetric(
                horizontal: WmSpacing.lg,
                vertical: WmSpacing.sm,
              ),
            ),
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: WmRadius.pillBorder),
            ),
            animationDuration: motionDuration,
            foregroundColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.disabled)) {
                return colors.textSecondary;
              }
              return colors.primary;
            }),
          ),
          child: child,
        ),
    };

    return Semantics(
      button: true,
      enabled: effectiveOnPressed != null,
      label: semanticLabel ?? label,
      child: button,
    );
  }
}
