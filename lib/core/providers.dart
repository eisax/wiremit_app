import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../data/repositories/dashboard_repository.dart';
import '../domain/models.dart';
import 'crypto_storage.dart';
import 'preferences_service.dart';

class DebugSettings {
  const DebugSettings({
    this.simulateDashboardFailure = false,
    this.simulateLivenessFailure = false,
    this.simulateCardIneligible = false,
    this.walletPlatformOverride,
  });

  final bool simulateDashboardFailure;
  final bool simulateLivenessFailure;
  final bool simulateCardIneligible;
  final WmWalletPlatform? walletPlatformOverride;

  WmWalletPlatform get effectiveWalletPlatform {
    if (walletPlatformOverride != null) return walletPlatformOverride!;
    if (!kIsWeb && Platform.isIOS) return WmWalletPlatform.apple;
    return WmWalletPlatform.google;
  }

  DebugSettings copyWith({
    bool? simulateDashboardFailure,
    bool? simulateLivenessFailure,
    bool? simulateCardIneligible,
    WmWalletPlatform? walletPlatformOverride,
    bool clearWalletOverride = false,
  }) {
    return DebugSettings(
      simulateDashboardFailure:
          simulateDashboardFailure ?? this.simulateDashboardFailure,
      simulateLivenessFailure:
          simulateLivenessFailure ?? this.simulateLivenessFailure,
      simulateCardIneligible:
          simulateCardIneligible ?? this.simulateCardIneligible,
      walletPlatformOverride: clearWalletOverride
          ? null
          : (walletPlatformOverride ?? this.walletPlatformOverride),
    );
  }
}

class DebugSettingsNotifier extends Notifier<DebugSettings> {
  @override
  DebugSettings build() => const DebugSettings();

  void setDashboardFailure(bool value) {
    state = state.copyWith(simulateDashboardFailure: value);
  }

  void setLivenessFailure(bool value) {
    state = state.copyWith(simulateLivenessFailure: value);
  }

  void setCardIneligible(bool value) {
    state = state.copyWith(simulateCardIneligible: value);
  }

  void setWalletPlatformOverride(WmWalletPlatform? platform) {
    if (platform == null) {
      state = state.copyWith(clearWalletOverride: true);
    } else {
      state = state.copyWith(walletPlatformOverride: platform);
    }
  }
}

final debugSettingsProvider =
    NotifierProvider<DebugSettingsNotifier, DebugSettings>(
      DebugSettingsNotifier.new,
    );

final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => PreferencesService(),
);

final cryptoStorageProvider = Provider<CryptoStorageService>(
  (ref) => CryptoStorageService(),
);

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => MockDashboardRepository(),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _load();
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final saved = await ref.read(preferencesServiceProvider).readThemeMode();
    state = saved;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(preferencesServiceProvider).saveThemeMode(mode);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class HideBalanceNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final saved = await ref.read(preferencesServiceProvider).readHideBalance();
    state = saved;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    await ref.read(preferencesServiceProvider).saveHideBalance(next);
  }
}

final hideBalanceProvider = NotifierProvider<HideBalanceNotifier, bool>(
  HideBalanceNotifier.new,
);

class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() async {
    final fail = ref.read(debugSettingsProvider).simulateDashboardFailure;
    return ref
        .read(dashboardRepositoryProvider)
        .fetchDashboard(simulateFailure: fail);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    final fail = ref.read(debugSettingsProvider).simulateDashboardFailure;
    state = await AsyncValue.guard(
      () => ref
          .read(dashboardRepositoryProvider)
          .fetchDashboard(simulateFailure: fail),
    );
  }

  void toggleFreeze() {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(
        card: current.card.copyWith(isFrozen: !current.card.isFrozen),
      ),
    );
  }

  void toggleContactless(bool enabled) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(
        card: current.card.copyWith(contactlessEnabled: enabled),
      ),
    );
  }

  void toggleOnlinePayments(bool enabled) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(
        card: current.card.copyWith(onlinePaymentsEnabled: enabled),
      ),
    );
  }

  void markCardInWallet(WalletStatus walletStatus) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(card: current.card.copyWith(walletStatus: walletStatus)),
    );
  }

  void setIdentityStatus(IdentityStatus status) {
    final current = state.valueOrNull;
    if (current == null) return;
    state = AsyncValue.data(
      current.copyWith(
        customer: current.customer.copyWith(identityStatus: status),
      ),
    );
  }
}

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(
      DashboardNotifier.new,
    );
