/// Persistent key/value storage contract used by the app.
///
/// Islamic World is offline-first, so *local* storage is the primary source of
/// truth. Part 0 defines only the seam and an in-memory implementation; a
/// platform-backed store (e.g. via a platform channel) can be swapped in later
/// without touching feature code, because features depend on this interface
/// rather than on a concrete implementation.
abstract interface class AppStorage {
  /// Prepares the store for use.
  Future<void> initialize();

  /// Returns the stored string for [key], or null when absent.
  String? readString(String key);

  /// Stores a string value.
  Future<void> writeString(String key, String value);

  /// Returns the stored boolean for [key], or null when absent.
  bool? readBool(String key);

  /// Stores a boolean value.
  Future<void> writeBool(String key, bool value);

  /// Removes the value stored under [key].
  Future<void> remove(String key);

  /// Removes every value.
  Future<void> clear();
}
