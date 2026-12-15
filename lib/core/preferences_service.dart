import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists user preferences (theme mode override and balance visibility)
/// across app launches.
class PreferencesService {
  PreferencesService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();

  static const _themeKey = 'wm_theme_mode';
  static const _hideBalanceKey = 'wm_hide_balance';

  final FlutterSecureStorage _storage;

  Future<ThemeMode> readThemeMode() async {
    try {
      final raw = await _storage.read(key: _themeKey);
      return switch (raw) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    } catch (_) {
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      await _storage.write(key: _themeKey, value: mode.name);
    } catch (_) {
      // Ignore storage failures in test/unsupported environments.
    }
  }

  Future<bool> readHideBalance() async {
    try {
      final raw = await _storage.read(key: _hideBalanceKey);
      return raw == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> saveHideBalance(bool hide) async {
    try {
      await _storage.write(key: _hideBalanceKey, value: hide.toString());
    } catch (_) {
      // Ignore storage failures in test/unsupported environments.
    }
  }
}
