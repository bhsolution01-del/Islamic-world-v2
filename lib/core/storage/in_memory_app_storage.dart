import 'app_storage.dart';

/// Volatile [AppStorage] implementation used while the platform-backed store is
/// not yet wired in.
///
/// It is a genuine, working implementation - not a stub that throws - so the
/// bootstrap path and any future repository can be exercised end to end.
class InMemoryAppStorage implements AppStorage {
  final Map<String, Object> _values = <String, Object>{};

  @override
  Future<void> initialize() async {
    // Nothing to prepare for the in-memory store.
  }

  @override
  String? readString(String key) {
    final Object? value = _values[key];
    return value is String ? value : null;
  }

  @override
  Future<void> writeString(String key, String value) async {
    _values[key] = value;
  }

  @override
  bool? readBool(String key) {
    final Object? value = _values[key];
    return value is bool ? value : null;
  }

  @override
  Future<void> writeBool(String key, bool value) async {
    _values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    _values.remove(key);
  }

  @override
  Future<void> clear() async {
    _values.clear();
  }
}
