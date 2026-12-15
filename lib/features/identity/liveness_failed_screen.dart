import 'package:flutter/material.dart';
import 'package:wm_ui/wm_ui.dart';


class LivenessFailedScreen extends StatelessWidget {
  const LivenessFailedScreen({
    super.key,
    required this.reason,
  });

  final String reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Selfie check'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colors.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.face_retouching_off_outlined,
                  size: 36,
                  color: colors.onErrorContainer,
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Text(
                "We couldn't confirm it's you",
                style: WmTypography.title.copyWith(color: colors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                reason,
                style: WmTypography.body.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.xl),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(WmSpacing.lg),
                decoration: BoxDecoration(
                  color: colors.surfaceVariant,
                  borderRadius: WmRadius.cardBorder,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tips for a quick pass',
                      style: WmTypography.heading
                          .copyWith(color: colors.textPrimary),
                    ),
                    const SizedBox(height: WmSpacing.sm),
                    _AdviceLine(
                      text: 'Face a window or lamp so your face is evenly lit.',
                      color: colors.textSecondary,
                    ),
                    _AdviceLine(
                      text: 'Remove sunglasses, tinted glasses, or hats.',
                      color: colors.textSecondary,
                    ),
                    _AdviceLine(
                      text: 'Follow each prompt slowly until the ring completes.',
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              WmButton(
                label: 'Try again',
                onPressed: () => Navigator.of(context).pop(true),
              ),
              const SizedBox(height: WmSpacing.xs),
              WmButton(
                label: 'Back to dashboard',
                variant: WmButtonVariant.text,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdviceLine extends StatelessWidget {
  const _AdviceLine({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: WmSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('• ', style: WmTypography.body.copyWith(color: color)),
          Expanded(
            child: Text(
              text,
              style: WmTypography.body.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
