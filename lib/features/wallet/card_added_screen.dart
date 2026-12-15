import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/models.dart';

/// Undrawn Screen 1: Card added confirmation screen designed in the Wiremit
/// design language.
class CardAddedScreen extends StatelessWidget {
  const CardAddedScreen({
    super.key,
    required this.card,
    required this.platform,
  });

  final WiremitCard card;
  final WmWalletPlatform platform;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final walletName = platform == WmWalletPlatform.apple
        ? 'Apple Wallet'
        : 'Google Wallet';

    return Scaffold(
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
                  color: colors.successContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 36,
                  color: colors.onSuccessContainer,
                ),
              ),
              const SizedBox(height: WmSpacing.xl),
              Text(
                'Added to $walletName',
                style: WmTypography.title.copyWith(color: colors.textPrimary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.sm),
              Text(
                'Your ${card.brand} ending in ${card.last4} is ready for contactless and in-app payments.',
                style: WmTypography.body.copyWith(color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: WmSpacing.xl),
              WmCardTile(
                cardholderName: card.cardholderName,
                last4: card.last4,
                expiry: card.expiry,
                walletBadge: 'In $walletName',
                brandIcon: SizedBox(
                  width: 54,
                  height: 22,
                  child: OverflowBox(
                    maxWidth: 72,
                    maxHeight: 72,
                    child: SvgPicture.asset(
                      'assets/icons/visa-outline-com.svg',
                      width: 64,
                      height: 64,
                      colorFilter: const ColorFilter.mode(
                        Colors.white,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                ),
              ),
              const Spacer(),
              WmButton(
                label: 'Done',
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
