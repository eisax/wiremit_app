import 'package:flutter/material.dart';

import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

/// Virtual Wiremit Visa card visual supporting masked/revealed details and frozen state.
class WmCardTile extends StatelessWidget {
  const WmCardTile({
    super.key,
    required this.cardholderName,
    required this.last4,
    required this.expiry,
    this.fullNumber,
    this.cvv,
    this.isRevealed = false,
    this.isFrozen = false,
    this.walletBadge,
    this.brandIcon,
  });

  final String cardholderName;
  final String last4;
  final String expiry;
  final String? fullNumber;
  final String? cvv;
  final bool isRevealed;
  final bool isFrozen;
  final String? walletBadge;
  final Widget? brandIcon;

  @override
  Widget build(BuildContext context) {
    final cardNumberText = isRevealed && fullNumber != null
        ? fullNumber!
        : '••••  ••••  ••••  $last4';

    return Semantics(
      label: isFrozen
          ? 'Wiremit Visa card ending in $last4, frozen'
          : 'Wiremit Visa card ending in $last4, expires $expiry',
      child: AnimatedContainer(
        duration: WmMotion.durationOf(context),
        curve: WmMotion.curve,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: WmRadius.cardBorder,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isFrozen
                ? const [Color(0xFF4E5B5E), Color(0xFF283438)]
                : const [Color(0xFF000506), Color(0xFF022731)],
          ),
        ),
        child: ClipRRect(
          borderRadius: WmRadius.cardBorder,
          child: Stack(
            children: [
              // Top-left solid faint arc circle
              Positioned(
                top: -46,
                left: -46,
                child: IgnorePointer(
                  child: Container(
                    width: 132,
                    height: 132,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
              ),
              // Top-right smaller faint arc circle
              Positioned(
                top: -28,
                right: -28,
                child: IgnorePointer(
                  child: Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.05),
                    ),
                  ),
                ),
              ),
              // Bottom-right slightly bigger transparent bordered arc circle
              Positioned(
                bottom: -64,
                right: -52,
                child: IgnorePointer(
                  child: Container(
                    width: 168,
                    height: 168,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ),
              if (!isFrozen)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: const Alignment(-1.1, -0.9),
                          end: const Alignment(1.1, 0.9),
                          stops: const [0.0, 0.3, 0.48, 0.66, 1.0],
                          colors: [
                            Colors.white.withValues(alpha: 0.0),
                            Colors.white.withValues(alpha: 0.04),
                            Colors.white.withValues(alpha: 0.16),
                            Colors.white.withValues(alpha: 0.04),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(WmSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'wiremit',
                          style: WmTypography.heading.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isFrozen)
                              Container(
                                margin: const EdgeInsets.only(
                                  right: WmSpacing.sm,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: WmSpacing.sm,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.16),
                                  borderRadius: WmRadius.pillBorder,
                                ),
                                child: Text(
                                  'FROZEN',
                                  style: WmTypography.caption.copyWith(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            brandIcon ??
                                Text(
                                  'VISA',
                                  style: WmTypography.heading.copyWith(
                                    color: Colors.white.withValues(alpha: 0.9),
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: WmSpacing.xl),
                    Text(
                      cardNumberText,
                      style: WmTypography.heading.copyWith(
                        color: Colors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        letterSpacing: 1.4,
                      ),
                    ),
                    const SizedBox(height: WmSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'CARDHOLDER',
                                style: WmTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 10,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                cardholderName.toUpperCase(),
                                style: WmTypography.body.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: WmSpacing.md),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'EXPIRES',
                              style: WmTypography.caption.copyWith(
                                color: Colors.white.withValues(alpha: 0.65),
                                fontSize: 10,
                                letterSpacing: 0.8,
                              ),
                            ),
                            Text(
                              expiry,
                              style: WmTypography.body.copyWith(
                                color: Colors.white,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (isRevealed && cvv != null) ...[
                          const SizedBox(width: WmSpacing.lg),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'CVV',
                                style: WmTypography.caption.copyWith(
                                  color: Colors.white.withValues(alpha: 0.65),
                                  fontSize: 10,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              Text(
                                cvv!,
                                style: WmTypography.body.copyWith(
                                  color: Colors.white,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    if (walletBadge != null) ...[
                      const SizedBox(height: WmSpacing.md),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: WmSpacing.sm,
                          vertical: WmSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: WmRadius.pillBorder,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: WmSpacing.xs),
                            Text(
                              walletBadge!,
                              style: WmTypography.caption.copyWith(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
