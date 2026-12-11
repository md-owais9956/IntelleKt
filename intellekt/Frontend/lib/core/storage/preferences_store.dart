import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Typed access to non-sensitive local preferences.
class PreferencesStore {
  PreferencesStore(this._prefs);

  final SharedPreferences _prefs;

  ThemeMode get themeMode {
    switch (_prefs.getString(StorageKeys.themeMode)) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light; // Light is the primary theme.
    }
  }

  Future<void> setThemeMode(ThemeMode mode) =>
      _prefs.setString(StorageKeys.themeMode, mode.name);

  String? get baseUrlOverride {
    final value = _prefs.getString(StorageKeys.baseUrlOverride);
    return (value == null || value.isEmpty) ? null : value;
  }

  Future<void> setBaseUrlOverride(String? url) async {
    if (url == null || url.isEmpty) {
      await _prefs.remove(StorageKeys.baseUrlOverride);
    } else {
      await _prefs.setString(StorageKeys.baseUrlOverride, url);
    }
  }

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> remove(String key) => _prefs.remove(key);
}
