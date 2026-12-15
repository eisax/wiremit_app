import 'package:flutter/material.dart';
import '../tokens/wm_layout.dart';
import '../tokens/wm_typography.dart';

enum WmWalletPlatform { apple, google }


class WmWalletButton extends StatelessWidget {
  const WmWalletButton({
    super.key,
    required this.platform,
    required this.onPressed,
    this.isLoading = false,
    this.leadingIcon,
  });

  final WmWalletPlatform platform;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Widget? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final isApple = platform == WmWalletPlatform.apple;
    final label =
        isApple ? 'Add to Apple Wallet' : 'Add to Google Wallet';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Apple Wallet button uses black fill (#000000) with crisp white border in dark mode.
    // Google Wallet button uses Google's dark surface (#1F1F1F) pill with subtle border.
    final bgColor = isApple ? const Color(0xFF000000) : const Color(0xFF1F1F1F);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.28)
        : Colors.black.withValues(alpha: 0.12);

    return Semantics(
      button: true,
      enabled: onPressed != null && !isLoading,
      label: label,
      child: Material(
        color: bgColor,
        shape: StadiumBorder(side: BorderSide(color: borderColor, width: 1)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: WmSpacing.buttonHeight,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: WmSpacing.xl,
                vertical: WmSpacing.md,
              ),
              child: isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        leadingIcon ?? _WalletGlyph(isApple: isApple),
                        const SizedBox(width: WmSpacing.md),
                        Flexible(
                          child: Text(
                            label,
                            style: WmTypography.button.copyWith(
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletGlyph extends StatelessWidget {
  const _WalletGlyph({required this.isApple});

  final bool isApple;

  @override
  Widget build(BuildContext context) {
    if (isApple) {
      // Stylized layered wallet card icon representing Apple Wallet.
      return Container(
        width: 26,
        height: 20,
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2E),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Container(height: 3.5, color: const Color(0xFF34C759)),
            Container(height: 3.5, color: const Color(0xFFFFCC00)),
            Container(height: 3.5, color: const Color(0xFFFF3B30)),
            Expanded(
              child: Container(color: const Color(0xFF007AFF)),
            ),
          ],
        ),
      );
    }

    // Stylized Google Wallet layered pass mark.
    return Container(
      width: 26,
      height: 20,
      decoration: BoxDecoration(
        color: const Color(0xFF303134),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 2,
            left: 2,
            right: 2,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF4285F4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            top: 5,
            left: 2,
            right: 2,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFF34A853),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 2,
            right: 2,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFFBBC05),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Positioned(
            bottom: 2,
            left: 2,
            right: 2,
            child: Container(
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFEA4335),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
