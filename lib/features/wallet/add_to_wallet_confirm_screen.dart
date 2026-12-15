import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/formatters.dart';
import '../../core/providers.dart';
import '../../core/validators.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import 'card_added_screen.dart';

class AddToWalletConfirmScreen extends ConsumerStatefulWidget {
  const AddToWalletConfirmScreen({
    super.key,
    required this.card,
    required this.customer,
    required this.platform,
  });

  final WiremitCard card;
  final Customer customer;
  final WmWalletPlatform platform;

  @override
  ConsumerState<AddToWalletConfirmScreen> createState() =>
      _AddToWalletConfirmScreenState();
}

class _AddToWalletConfirmScreenState
    extends ConsumerState<AddToWalletConfirmScreen> {
  String _code = '';
  bool _acceptedTerms = false;
  bool _isSubmitting = false;
  String? _otpError;
  String? _flowError;
  int _wrongAttempts = 0;
  int _resendSeconds = 42;
  Timer? _resendTimer;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 42);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  Future<void> _submit() async {
    final isIneligible =
        ref.read(debugSettingsProvider).simulateCardIneligible ||
        !widget.card.isEligibleForWallet;
    if (isIneligible) {
      setState(() {
        _flowError = 'This card is not eligible for digital wallet provisioning right now. Contact Wiremit support.';
      });
      return;
    }

    if (_wrongAttempts >= 3) {
      setState(() {
        _flowError = 'Too many incorrect attempts. Please request a new code or try again later.';
      });
      return;
    }

    final validationError = WmValidators.validateWalletOtp(_code);
    if (validationError != null) {
      setState(() {
        _wrongAttempts += 1;
        _otpError = validationError;
        if (_wrongAttempts >= 3) {
          _flowError = 'Too many incorrect attempts (3/3). Verification locked for this session.';
        }
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _otpError = null;
      _flowError = null;
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    final newStatus = widget.platform == WmWalletPlatform.apple
        ? WalletStatus.inAppleWallet
        : WalletStatus.inGoogleWallet;
    ref.read(dashboardProvider.notifier).markCardInWallet(newStatus);

    await Navigator.of(context).pushReplacement(
      WmPageRoute<void>(
        builder: (_) => CardAddedScreen(
          card: widget.card.copyWith(walletStatus: newStatus),
          platform: widget.platform,
        ),
      ),
    );
  }

  void _showTermsSheet() {
    final colors = context.wmColors;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Card terms for digital wallets',
                style: WmTypography.title.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: WmSpacing.md),
              Text(
                'By adding your Wiremit Visa card to a digital wallet, you agree that tokenized card credentials are stored securely on your device and protected by your device passcode or biometrics.',
                style: WmTypography.body.copyWith(color: colors.textSecondary),
              ),
              const SizedBox(height: WmSpacing.xl),
              WmButton(
                label: 'I understand',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    final walletName = widget.platform == WmWalletPlatform.apple
        ? 'Apple Wallet'
        : 'Google Wallet';
    final canSubmit =
        _code.length == 6 &&
        _acceptedTerms &&
        !_isSubmitting &&
        _wrongAttempts < 3;

    return Scaffold(
      appBar: AppBar(title: Text('Add to $walletName')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(WmSpacing.md),
                        decoration: BoxDecoration(
                          color: colors.surfaceVariant,
                          borderRadius: WmRadius.cardBorder,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 28,
                              decoration: BoxDecoration(
                                color: const Color(0xFF022731),
                                borderRadius: BorderRadius.circular(5),
                              ),
                            ),
                            const SizedBox(width: WmSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${widget.card.brand} ${WmFormatters.maskedCardShort(widget.card.last4)}',
                                    style: WmTypography.body.copyWith(
                                      color: colors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    '${widget.customer.fullName} · Expires ${widget.card.expiry}',
                                    style: WmTypography.caption.copyWith(
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: WmSpacing.xl),
                      Text(
                        "Confirm it's you",
                        style: WmTypography.title.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: WmSpacing.xs),
                      Text(
                        'We sent a 6-digit code to ${widget.customer.maskedPhone}.',
                        style: WmTypography.body.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: WmSpacing.lg),
                      WmCodeInput(
                        label: 'Verification code',
                        errorText: _otpError,
                        onChanged: (value) {
                          setState(() {
                            _code = value;
                            _otpError = null;
                          });
                        },
                      ),
                      const SizedBox(height: WmSpacing.md),
                      Center(
                        child: _resendSeconds > 0
                            ? Text(
                                'Resend code in ${WmFormatters.countdown(_resendSeconds)}',
                                style: WmTypography.caption.copyWith(
                                  color: colors.textSecondary,
                                ),
                              )
                            : TextButton(
                                onPressed: () {
                                  setState(() {
                                    _wrongAttempts = 0;
                                    _flowError = null;
                                    _otpError = null;
                                  });
                                  _startResendTimer();
                                },
                                child: Text(
                                  'Resend code',
                                  style: WmTypography.button.copyWith(
                                    color: colors.primary,
                                  ),
                                ),
                              ),
                      ),
                      const SizedBox(height: WmSpacing.lg),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        value: _acceptedTerms,
                        onChanged: (val) =>
                            setState(() => _acceptedTerms = val ?? false),
                        title: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'I agree to the ',
                              style: WmTypography.caption.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            GestureDetector(
                              onTap: _showTermsSheet,
                              child: Text(
                                'card terms for digital wallets',
                                style: WmTypography.caption.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_flowError != null) ...[
                        const SizedBox(height: WmSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(WmSpacing.md),
                          decoration: BoxDecoration(
                            color: colors.errorContainer,
                            borderRadius: WmRadius.inputBorder,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.error_outline,
                                color: colors.onErrorContainer,
                              ),
                              const SizedBox(width: WmSpacing.sm),
                              Expanded(
                                child: Text(
                                  _flowError!,
                                  style: WmTypography.caption.copyWith(
                                    color: colors.onErrorContainer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: WmSpacing.md),
              WmButton(
                label: _isSubmitting
                    ? 'Adding to $walletName...'
                    : 'Verify and add card',
                isLoading: _isSubmitting,
                onPressed: canSubmit ? _submit : null,
              ),
              const SizedBox(height: WmSpacing.xs),
              Center(
                child: WmButton(
                  label: 'Cancel',
                  variant: WmButtonVariant.text,
                  fullWidth: false,
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
