import 'dart:io';

/// Locates the canonical read-only Quran dataset on the local filesystem.
///
/// Part 2A's `LocalQuranDataSource` reads the project-root `quran/` directory.
/// This locator answers the only question it cannot answer itself — *where is
/// that directory* — and returns null when it is not present.
///
/// Resolution order:
/// 1. `--dart-define=QURAN_ROOT_PATH=<path>` (explicit, useful for CI/device runs)
/// 2. Walk up from the current working directory looking for
///    `quran/hafs-kfqc/svg/001.svg`, which proves the dataset is there.
///
/// It probes exactly one file per level and never scans the dataset itself.
/// It is deliberately *read-only*: nothing here writes, moves or copies data.
abstract final class QuranDatasetLocator {
  /// `--dart-define` key for supplying the dataset root explicitly.
  static const String rootPathDefine = 'QURAN_ROOT_PATH';

  static const String _separator = '/';

  static const String _probeRelative =
      'quran${_separator}hafs-kfqc${_separator}svg${_separator}001.svg';

  /// Returns the `quran/` directory (with a trailing separator) or null.
  static String? resolveRootPath({Directory? startFrom}) {
    const String fromBuild = String.fromEnvironment(rootPathDefine);
    if (fromBuild.isNotEmpty) {
      return fromBuild.endsWith(_separator) ? fromBuild : '$fromBuild$_separator';
    }
    return _walkUp(startFrom ?? Directory.current);
  }

  static String? _walkUp(Directory start) {
    Directory current = start;
    for (int depth = 0; depth < 6; depth++) {
      final String probe = _join(current.path, _probeRelative);
      if (File(probe).existsSync()) {
        return _join(current.path, 'quran') + _separator;
      }
      final Directory parent = current.parent;
      if (parent.path == current.path) {
        return null;
      }
      current = parent;
    }
    return null;
  }

  /// Joins with `/`, which both platforms accept. Trailing separators of either
  /// style are stripped first so a Windows `C:\dir\` does not become `C:\dir\/`.
  static String _join(String base, String relative) {
    final String trimmed = base.endsWith('/') || base.endsWith('\\')
        ? base.substring(0, base.length - 1)
        : base;
    return '$trimmed/$_separator$relative';
  }
}
