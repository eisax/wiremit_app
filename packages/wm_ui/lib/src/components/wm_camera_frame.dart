import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../tokens/wm_colors.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';


class WmDocumentCameraFrame extends StatelessWidget {
  const WmDocumentCameraFrame({
    super.key,
    required this.preview,
    this.label = 'Camera preview',
    this.isCaptured = false,
  });

  final Widget preview;
  final String label;
  final bool isCaptured;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    return Semantics(
      label: label,
      child: AspectRatio(
        aspectRatio: 1.45,
        child: Container(
          decoration: BoxDecoration(
            color: colors.surfaceVariant,
            borderRadius: WmRadius.cardBorder,
            border: Border.all(
              color: isCaptured ? colors.success : colors.border,
              width: isCaptured ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              preview,
              Padding(
                padding: const EdgeInsets.all(WmSpacing.lg),
                child: CustomPaint(
                  painter: _CornerBracketsPainter(
                    color: isCaptured ? colors.success : colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CornerBracketsPainter extends CustomPainter {
  _CornerBracketsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const len = 24.0;
    // Top-left
    canvas.drawLine(Offset.zero, const Offset(len, 0), paint);
    canvas.drawLine(Offset.zero, const Offset(0, len), paint);
    // Top-right
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - len, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, len), paint);
    // Bottom-left
    canvas.drawLine(Offset(0, size.height), Offset(len, size.height), paint);
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - len), paint);
    // Bottom-right
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width - len, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width, size.height),
      Offset(size.width, size.height - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CornerBracketsPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Face oval frame with animated progress arc for the liveness check.
class WmLivenessOvalFrame extends StatelessWidget {
  const WmLivenessOvalFrame({
    super.key,
    required this.preview,
    required this.progress,
    this.hasError = false,
  });

  final Widget preview;
  final double progress;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final activeColor = hasError ? colors.error : colors.primary;

    return SizedBox(
      width: 240,
      height: 300,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ClipOval(
            child: SizedBox(
              width: 224,
              height: 284,
              child: ColoredBox(
                color: colors.surfaceVariant,
                child: preview,
              ),
            ),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
            duration: WmMotion.durationOf(context),
            curve: WmMotion.curve,
            builder: (context, value, _) {
              return CustomPaint(
                size: const Size(240, 300),
                painter: _OvalProgressPainter(
                  progress: value,
                  trackColor: colors.border,
                  activeColor: activeColor,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _OvalProgressPainter extends CustomPainter {
  _OvalProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 8);
    final trackPaint = Paint()
      ..color = trackColor
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    canvas.drawOval(rect, trackPaint);

    if (progress > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OvalProgressPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.activeColor != activeColor ||
      oldDelegate.trackColor != trackColor;
}

/// Small pill tip badge used under document capture and liveness prompts.
class WmTipChip extends StatelessWidget {
  const WmTipChip({
    super.key,
    required this.label,
    this.isChecked = false,
    this.isActive = false,
  });

  final String label;
  final bool isChecked;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final bg = isChecked
        ? colors.successContainer
        : isActive
            ? colors.textPrimary
            : colors.surface;
    final fg = isChecked
        ? colors.onSuccessContainer
        : isActive
            ? colors.surface
            : colors.textSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: WmSpacing.md,
        vertical: WmSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: WmRadius.pillBorder,
        border: Border.all(
          color: isChecked
              ? colors.success
              : isActive
                  ? colors.textPrimary
                  : colors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isChecked) ...[
            Icon(Icons.check, size: 14, color: fg),
            const SizedBox(width: WmSpacing.xs),
          ],
          Text(
            label,
            style: WmTypography.caption.copyWith(
              color: fg,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
