import 'package:shared_preferences/shared_preferences.dart';

import 'app_storage.dart';

/// [AppStorage] backed by `SharedPreferences` (Android `SharedPreferences`,
/// iOS `NSUserDefaults`). Fully local and offline - nothing leaves the device.
class SharedPrefsAppStorage implements AppStorage {
  SharedPrefsAppStorage._(this._prefs);

  final SharedPreferences _prefs;

  /// Opens the persistent store, or returns null when it cannot be opened so
  /// callers can fall back to a volatile store instead of crashing at startup.
  static Future<SharedPrefsAppStorage?> tryOpen() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return SharedPrefsAppStorage._(prefs);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> initialize() async {
    // The store is already open when this instance exists.
  }

  @override
  String? readString(String key) => _prefs.getString(key);

  @override
  Future<void> writeString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  @override
  bool? readBool(String key) => _prefs.getBool(key);

  @override
  Future<void> writeBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  @override
  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  @override
  Future<void> clear() async {
    await _prefs.clear();
  }
}
