import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:local_auth/local_auth.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/providers.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import 'add_to_wallet_confirm_screen.dart';

/// Screen 2: Card details (Flow A).
class CardDetailsScreen extends ConsumerStatefulWidget {
  const CardDetailsScreen({super.key, this.showBackButton = true});

  final bool showBackButton;

  @override
  ConsumerState<CardDetailsScreen> createState() => _CardDetailsScreenState();
}

class _CardDetailsScreenState extends ConsumerState<CardDetailsScreen>
    with WidgetsBindingObserver {
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isRevealed = false;
  int _revealSecondsLeft = 0;
  Timer? _revealTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _revealTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Privacy: immediately hide card details when entering the app switcher.
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _hideDetails();
    }
  }

  void _hideDetails() {
    _revealTimer?.cancel();
    if (_isRevealed && mounted) {
      setState(() {
        _isRevealed = false;
        _revealSecondsLeft = 0;
      });
    }
  }

  Future<void> _onToggleReveal() async {
    if (_isRevealed) {
      _hideDetails();
      return;
    }

    var authenticated = false;
    try {
      final canCheck =
          await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
      if (canCheck) {
        authenticated = await _localAuth.authenticate(
          localizedReason: 'Authenticate to view your Wiremit card details',
          options: const AuthenticationOptions(
            biometricOnly: false,
            stickyAuth: true,
          ),
        );
      } else {
        // Simulator fallback when no biometrics or passcode are enrolled.
        authenticated = await _confirmSimulatorPasscode();
      }
    } catch (_) {
      // Fallback for test/simulator environments without platform channel.
      authenticated = await _confirmSimulatorPasscode();
    }

    if (!authenticated || !mounted) return;

    _revealTimer?.cancel();
    setState(() {
      _isRevealed = true;
      _revealSecondsLeft = 30;
    });
    _revealTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_revealSecondsLeft <= 1) {
        _hideDetails();
      } else {
        setState(() => _revealSecondsLeft -= 1);
      }
    });
  }

  Future<bool> _confirmSimulatorPasscode() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm device passcode'),
        content: const Text(
          'Biometrics are unavailable on this simulator. Confirm to reveal card details for 30 seconds.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  void _showLimitsSheet(BuildContext context) {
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
                'Card limits',
                style: WmTypography.title.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: WmSpacing.md),
              const WmListRow(
                leadingIcon: Icons.today_outlined,
                title: 'Daily spending limit',
                subtitle: 'USD 1,500.00 remaining today',
                trailingAmount: 'USD 2,000.00',
              ),
              const WmListRow(
                leadingIcon: Icons.calendar_month_outlined,
                title: 'Monthly spending limit',
                subtitle: 'Resets on 1 January',
                trailingAmount: 'USD 10,000.00',
              ),
              const SizedBox(height: WmSpacing.md),
              WmButton(
                label: 'Close',
                variant: WmButtonVariant.secondary,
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
    final dashboardAsync = ref.watch(dashboardProvider);
    final debug = ref.watch(debugSettingsProvider);
    final platform = debug.effectiveWalletPlatform;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: widget.showBackButton,
        title: Text(widget.showBackButton ? 'Your card' : 'Cards'),
      ),
      body: dashboardAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(WmSpacing.screenPadding),
          child: Column(
            children: [
              WmSkeleton(height: 190),
              SizedBox(height: WmSpacing.xl),
              WmSkeleton(height: 52),
            ],
          ),
        ),
        error: (err, _) => Center(
          child: WmButton(
            label: 'Retry',
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
            fullWidth: false,
          ),
        ),
        data: (data) {
          final card = data.card;
          final walletLabel = switch (card.walletStatus) {
            WalletStatus.inAppleWallet => 'In Apple Wallet',
            WalletStatus.inGoogleWallet => 'In Google Wallet',
            WalletStatus.notAdded => null,
          };

          return ListView(
            padding: const EdgeInsets.all(WmSpacing.screenPadding),
            children: [
              WmCardTile(
                cardholderName: card.cardholderName,
                last4: card.last4,
                expiry: card.expiry,
                // Mock PAN & CVV held only in memory and never logged.
                fullNumber: '4532  8910  3341  ${card.last4}',
                cvv: '842',
                isRevealed: _isRevealed,
                isFrozen: card.isFrozen,
                walletBadge: walletLabel,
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
              if (_isRevealed) ...[
                const SizedBox(height: WmSpacing.sm),
                Text(
                  'Details hide automatically in ${_revealSecondsLeft}s',
                  textAlign: TextAlign.center,
                  style: WmTypography.caption.copyWith(color: colors.primary),
                ),
              ],
              const SizedBox(height: WmSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _CardActionPill(
                    icon: card.isFrozen
                        ? Icons.ac_unit
                        : Icons.ac_unit_outlined,
                    label: card.isFrozen ? 'Unfreeze' : 'Freeze',
                    isActive: card.isFrozen,
                    onTap: () =>
                        ref.read(dashboardProvider.notifier).toggleFreeze(),
                  ),
                  _CardActionPill(
                    icon: _isRevealed
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    label: _isRevealed ? 'Hide details' : 'Show details',
                    isActive: _isRevealed,
                    onTap: _onToggleReveal,
                  ),
                  _CardActionPill(
                    icon: Icons.tune_outlined,
                    label: 'Limits',
                    onTap: () => _showLimitsSheet(context),
                  ),
                ],
              ),
              const SizedBox(height: WmSpacing.xl),
              if (!card.isInWallet) ...[
                WmWalletButton(
                  platform: platform,
                  leadingIcon: platform == WmWalletPlatform.google
                      ? SvgPicture.asset(
                          'assets/icons/google-pay-outline.svg',
                          width: 24,
                          height: 24,
                        )
                      : SizedBox(
                          width: 44,
                          height: 24,
                          child: OverflowBox(
                            maxWidth: 52,
                            maxHeight: 52,
                            child: SvgPicture.asset(
                              'assets/icons/brand-apple-pay-outline.svg',
                              width: 48,
                              height: 48,
                              colorFilter: const ColorFilter.mode(
                                Colors.white,
                                BlendMode.srcIn,
                              ),
                            ),
                          ),
                        ),
                  onPressed: () {
                    Navigator.of(context).push(
                      WmPageRoute<void>(
                        builder: (_) => AddToWalletConfirmScreen(
                          card: card,
                          customer: data.customer,
                          platform: platform,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: WmSpacing.xs),
                Text(
                  platform == WmWalletPlatform.apple
                      ? 'Add your Wiremit Visa to Apple Pay'
                      : 'Add your Wiremit Visa to Google Pay',
                  textAlign: TextAlign.center,
                  style: WmTypography.caption.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ] else ...[
                Container(
                  padding: const EdgeInsets.all(WmSpacing.lg),
                  decoration: BoxDecoration(
                    color: colors.successContainer,
                    borderRadius: WmRadius.cardBorder,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: colors.onSuccessContainer,
                      ),
                      const SizedBox(width: WmSpacing.md),
                      Expanded(
                        child: Text(
                          walletLabel ?? 'Added to wallet',
                          style: WmTypography.body.copyWith(
                            color: colors.onSuccessContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: WmSpacing.xl),
              Text(
                'CARD',
                style: WmTypography.caption.copyWith(
                  color: colors.textSecondary,
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: WmSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Status',
                    style: WmTypography.body.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                  WmStatusChip(
                    label: card.isFrozen ? 'Frozen' : 'Active',
                    kind: WmStatusKind.neutral,
                  ),
                ],
              ),
              const SizedBox(height: WmSpacing.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Contactless payments',
                  style: WmTypography.body.copyWith(color: colors.textPrimary),
                ),
                value: card.contactlessEnabled,
                onChanged: (val) =>
                    ref.read(dashboardProvider.notifier).toggleContactless(val),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Online payments',
                  style: WmTypography.body.copyWith(color: colors.textPrimary),
                ),
                value: card.onlinePaymentsEnabled,
                onChanged: (val) => ref
                    .read(dashboardProvider.notifier)
                    .toggleOnlinePayments(val),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CardActionPill extends StatelessWidget {
  const _CardActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final colors = context.wmColors;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: WmRadius.cardBorder,
        child: Padding(
          padding: const EdgeInsets.all(WmSpacing.sm),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isActive ? colors.primary : colors.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: Theme.of(context).brightness == Brightness.dark
                            ? 0.28
                            : 0.08,
                      ),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: isActive ? colors.onPrimary : colors.textPrimary,
                ),
              ),
              const SizedBox(height: WmSpacing.xs),
              Text(
                label,
                style: WmTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
