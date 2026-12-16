import 'package:flutter/material.dart';

import '../storage/app_storage.dart';

/// App-shell level preferences, persisted on device.
///
/// Keeps the state that must survive a restart: the user's theme mode and
/// whether the first-run experience has been completed. Deliberately small -
/// feature preferences (riwayah, calculation method, ...) belong to their own
/// features when those are implemented.
class AppSettings extends ChangeNotifier {
  AppSettings._(this._storage, ThemeMode themeMode, bool hasSeenFirstRun)
      : _themeMode = themeMode,
        _hasSeenFirstRun = hasSeenFirstRun;

  /// Key used to persist the selected theme mode.
  static const String themeModeKey = 'settings.theme_mode';

  /// Key used to persist completion of the first-run experience.
  static const String firstRunKey = 'settings.has_seen_first_run';

  final AppStorage _storage;
  ThemeMode _themeMode;
  bool _hasSeenFirstRun;

  /// Reads persisted preferences, falling back to safe defaults.
  factory AppSettings.fromStorage(AppStorage storage) {
    return AppSettings._(
      storage,
      _modeFromStorage(storage.readString(themeModeKey)),
      storage.readBool(firstRunKey) ?? false,
    );
  }

  /// The active theme mode. Defaults to following the system setting.
  ThemeMode get themeMode => _themeMode;

  /// Whether the first-run experience still needs to be shown.
  bool get isFirstRunPending => !_hasSeenFirstRun;

  /// Applies and persists [mode]; the UI updates immediately via listeners.
  Future<void> setThemeMode(ThemeMode mode) async {
    if (mode == _themeMode) {
      return;
    }
    _themeMode = mode;
    notifyListeners();
    await _storage.writeString(themeModeKey, _storageKey(mode));
  }

  /// Records that the first-run experience has been completed, persistently.
  Future<void> completeFirstRun() async {
    if (_hasSeenFirstRun) {
      return;
    }
    _hasSeenFirstRun = true;
    notifyListeners();
    await _storage.writeBool(firstRunKey, true);
  }

  static String _storageKey(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
    }
  }

  static ThemeMode _modeFromStorage(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }
}
