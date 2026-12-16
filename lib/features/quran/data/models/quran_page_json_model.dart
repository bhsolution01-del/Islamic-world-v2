import 'package:flutter/foundation.dart';

import '../../domain/models/quran_page_key.dart';

/// A decoded 2D point in page units.
///
/// Only produced for the simple `"x,y x,y ..."` polygon form. Path-style
/// sources never become points here.
@immutable
class QuranPoint {
  const QuranPoint(this.x, this.y);

  final double x;
  final double y;
}

/// Helpers for the two polygon encodings found in the datasets.
abstract final class QuranPolygon {
  /// True when [source] starts with an `M`/`m` path command (possibly after
  /// whitespace), which is the Warsh whole-page path style.
  static bool looksLikePath(String source) {
    return RegExp(r'^\s*[Mm]\s').hasMatch(source);
  }

  /// Parses `"x,y x,y ..."` into points, or returns null when the source is
  /// path-style or otherwise unparseable.
  ///
  /// Best-effort and allocation-light; Part 2B chooses how to render.
  static List<QuranPoint>? parsePointList(String source) {
    final List<String> tokens =
        source.split(RegExp(r'\s+')).where((String t) => t.isNotEmpty).toList();
    if (tokens.isEmpty) {
      return null;
    }
    final List<QuranPoint> points = <QuranPoint>[];
    for (final String token in tokens) {
      final List<String> parts = token.split(',');
      if (parts.length != 2) {
        return null;
      }
      final double? x = double.tryParse(parts[0]);
      final double? y = double.tryParse(parts[1]);
      if (x == null || y == null) {
        return null;
      }
      points.add(QuranPoint(x, y));
    }
    return points;
  }
}

/// One ayah bounding entry of a per-page `NNN.json` file.
///
/// A single ayah may legitimately appear more than once in a file (and on more
/// than one page) when it spans a page boundary — e.g. Warsh 4:44 on pages
/// 085/086. The data layer records each entry as-is and never tries to merge
/// or "fix" them.
@immutable
class QuranAyahBox {
  const QuranAyahBox({
    required this.surahNumber,
    required this.ayahNumber,
    required this.x,
    required this.y,
    required this.polygonSource,
  });

  final int surahNumber;
  final int ayahNumber;

  /// Marker anchor recorded by the dataset, in page units.
  final double x;
  final double y;

  /// The `polygon` value exactly as stored on disk.
  ///
  /// Hafs entries use a whitespace-separated coordinate list; Warsh entries
  /// use either that form or an `M/L/Z` SVG path string — including compound
  /// multi-subpath strings for ayahs spanning parts of a page. Never
  /// normalised here; Part 2B consumes it.
  final String polygonSource;

  /// Coordinates for the simple `"x,y x,y ..."` form; null for path-style or
  /// otherwise unparseable sources.
  List<QuranPoint>? get polygonPoints =>
      QuranPolygon.parsePointList(polygonSource);

  /// True when [polygonSource] uses `M/L/Z` path commands.
  bool get isPathPolygon => QuranPolygon.looksLikePath(polygonSource);
}

/// The decoded content of one per-page `NNN.json` file.
@immutable
class QuranPageLayout {
  const QuranPageLayout({
    required this.key,
    required this.ayahBoxes,
  });

  final QuranPageKey key;

  /// The file's ayah boxes in dataset order (surah order within the page).
  final List<QuranAyahBox> ayahBoxes;
}
