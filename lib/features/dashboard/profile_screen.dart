import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../core/providers.dart';
import '../../core/wm_page_route.dart';
import '../../domain/models.dart';
import '../gallery/component_gallery_screen.dart';

/// Profile, theme override, debug switches, and Component Gallery entry point.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.wmColors;
    final themeMode = ref.watch(themeModeProvider);
    final debug = ref.watch(debugSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(WmSpacing.screenPadding),
        children: [
          Text(
            'Appearance',
            style: WmTypography.heading.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: WmSpacing.sm),
          WmSegmentedControl<ThemeMode>(
            options: const [ThemeMode.system, ThemeMode.light, ThemeMode.dark],
            selected: themeMode,
            labelBuilder: (mode) => switch (mode) {
              ThemeMode.system => 'System',
              ThemeMode.light => 'Light',
              ThemeMode.dark => 'Dark',
            },
            onChanged: (mode) =>
                ref.read(themeModeProvider.notifier).setThemeMode(mode),
          ),
          const SizedBox(height: WmSpacing.xl),
          Text(
            'Design System',
            style: WmTypography.heading.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: WmSpacing.sm),
          WmListRow(
            leadingIcon: Icons.widgets_outlined,
            title: 'Component Gallery',
            subtitle: 'Preview every wm_ui component in light & dark modes',
            onTap: () {
              Navigator.of(context).push(
                WmPageRoute<void>(
                  builder: (_) => const ComponentGalleryScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: WmSpacing.xl),
          Text(
            'Debug Switches (Mock Controls)',
            style: WmTypography.heading.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: WmSpacing.xs),
          Text(
            'Use these switches to verify error, failure, and platform states.',
            style: WmTypography.caption.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: WmSpacing.sm),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Simulate dashboard load failure',
              style: WmTypography.body.copyWith(color: colors.textPrimary),
            ),
            subtitle: Text(
              'Triggers error state on next refresh',
              style: WmTypography.caption.copyWith(color: colors.textSecondary),
            ),
            value: debug.simulateDashboardFailure,
            onChanged: (val) {
              ref.read(debugSettingsProvider.notifier).setDashboardFailure(val);
              ref.read(dashboardProvider.notifier).refresh();
            },
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Simulate liveness check failure',
              style: WmTypography.body.copyWith(color: colors.textPrimary),
            ),
            subtitle: Text(
              'Forces the liveness check to fail into Liveness failed',
              style: WmTypography.caption.copyWith(color: colors.textSecondary),
            ),
            value: debug.simulateLivenessFailure,
            onChanged: (val) => ref
                .read(debugSettingsProvider.notifier)
                .setLivenessFailure(val),
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Simulate card not eligible for wallet',
              style: WmTypography.body.copyWith(color: colors.textPrimary),
            ),
            value: debug.simulateCardIneligible,
            onChanged: (val) =>
                ref.read(debugSettingsProvider.notifier).setCardIneligible(val),
          ),
          const SizedBox(height: WmSpacing.md),
          Text(
            'Wallet button platform preview',
            style: WmTypography.caption.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: WmSpacing.sm),
          WmSegmentedControl<String>(
            options: const ['auto', 'apple', 'google'],
            selected: switch (debug.walletPlatformOverride) {
              null => 'auto',
              WmWalletPlatform.apple => 'apple',
              WmWalletPlatform.google => 'google',
            },
            labelBuilder: (val) => switch (val) {
              'auto' => 'Native OS',
              'apple' => 'Apple Wallet',
              _ => 'Google Wallet',
            },
            onChanged: (val) {
              final override = switch (val) {
                'apple' => WmWalletPlatform.apple,
                'google' => WmWalletPlatform.google,
                _ => null,
              };
              ref
                  .read(debugSettingsProvider.notifier)
                  .setWalletPlatformOverride(override);
            },
          ),
          const SizedBox(height: WmSpacing.lg),
          Text(
            'Identity status preview',
            style: WmTypography.caption.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: WmSpacing.sm),
          WmSegmentedControl<IdentityStatus>(
            options: IdentityStatus.values,
            selected:
                ref
                    .watch(dashboardProvider)
                    .valueOrNull
                    ?.customer
                    .identityStatus ??
                IdentityStatus.notStarted,
            labelBuilder: (status) => switch (status) {
              IdentityStatus.notStarted => 'Not started',
              IdentityStatus.inReview => 'In review',
              IdentityStatus.verified => 'Verified',
            },
            onChanged: (status) =>
                ref.read(dashboardProvider.notifier).setIdentityStatus(status),
          ),
        ],
      ),
    );
  }
}
