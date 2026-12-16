import 'package:flutter/foundation.dart';

/// The two Quran transmissions (riwayahs) shipped with Islamic World.
///
/// This enum is the single vocabulary for "which Mushaf" across the data
/// layer, and — via [rootDirectoryName] — the only place that maps a riwayah
/// to its on-disk dataset directory. No other file may hard-code these paths.
///
/// Actual on-disk layout (verified, read-only):
///   quran/hafs-kfqc/{svg,json}
///   quran/warsh-kfqc/{svg,json}
enum QuranRiwayah {
  /// Hafs ʿan ʿAsim transmission.
  hafs,

  /// Warsh ʿan Nafiʿ transmission.
  warsh;

  /// Display name used in developer-facing logs and diagnostics.
  String get displayName {
    switch (this) {
      case QuranRiwayah.hafs:
        return 'Hafs';
      case QuranRiwayah.warsh:
        return 'Warsh';
    }
  }

  /// Directory name of this riwayah's dataset under the `quran/` root.
  ///
  /// Kept in exactly one place so a future asset-bundled source can reuse the
  /// same relative layout without touching callers.
  String get rootDirectoryName {
    switch (this) {
      case QuranRiwayah.hafs:
        return 'hafs-kfqc';
      case QuranRiwayah.warsh:
        return 'warsh-kfqc';
    }
  }
}

/// Errors specific to riwayah handling.
@immutable
class QuranRiwayahException implements Exception {
  const QuranRiwayahException(this.message);

  final String message;

  @override
  String toString() => 'QuranRiwayahException: $message';
}

/// Parses a directory-style riwayah token such as `"hafs"`, `"hafs-kfqc"`,
/// `"warsh"` or `"warsh-kfqc"` into a [QuranRiwayah].
///
/// Throws [QuranRiwayahException] for anything else. Never guesses, never
/// falls back from one transmission to the other.
QuranRiwayah quranRiwayahFromToken(String token) {
  final String normalized = token.trim().toLowerCase();
  if (normalized == 'hafs' || normalized == 'hafs-kfqc') {
    return QuranRiwayah.hafs;
  }
  if (normalized == 'warsh' || normalized == 'warsh-kfqc') {
    return QuranRiwayah.warsh;
  }
  throw QuranRiwayahException('Unsupported riwayah token: "$token".');
}
