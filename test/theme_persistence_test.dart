import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_world/core/services/app_settings.dart';
import 'package:islamic_world/core/storage/app_storage.dart';
import 'package:islamic_world/core/storage/shared_prefs_app_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('theme mode defaults to following the system setting', () async {
    final AppSettings settings = await _openSettings();

    expect(settings.themeMode, ThemeMode.system);
    expect(settings.isFirstRunPending, isTrue);
  });

  test('theme mode is written through to local storage', () async {
    final AppSettings settings = await _openSettings();

    await settings.setThemeMode(ThemeMode.dark);

    expect(settings.themeMode, ThemeMode.dark);
    expect((await _store()).readString(AppSettings.themeModeKey), 'dark');
  });

  test('a persisted theme mode is restored on a later launch', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppSettings.themeModeKey: 'light',
      AppSettings.firstRunKey: true,
    });

    final AppSettings settings = await _openSettings();

    expect(settings.themeMode, ThemeMode.light);
    expect(settings.isFirstRunPending, isFalse);
  });

  test('completing first run survives a restart', () async {
    final AppSettings settings = await _openSettings();
    await settings.completeFirstRun();

    // Re-open the store, as a fresh app launch would.
    final AppSettings reopened = await _openSettings();

    expect(settings.isFirstRunPending, isFalse);
    expect(reopened.isFirstRunPending, isFalse);
    expect((await _store()).readBool(AppSettings.firstRunKey), isTrue);
  });

  test('an unrecognised stored value falls back to the system theme', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AppSettings.themeModeKey: 'not-a-theme',
    });

    final AppSettings settings = await _openSettings();

    expect(settings.themeMode, ThemeMode.system);
  });
}

Future<AppSettings> _openSettings() async {
  final AppStorage storage = (await SharedPrefsAppStorage.tryOpen())!;
  return AppSettings.fromStorage(storage);
}

/// Re-opens the backing store, as a fresh app launch would.
Future<AppStorage> _store() async {
  return (await SharedPrefsAppStorage.tryOpen())!;
}

