import 'package:flutter/foundation.dart';

/// The root `<svg viewBox="minX minY width height">` values of a KFQC page.
///
/// KFQC pages do **not** all use `0 0 width height`: early pages carry negative
/// origins (e.g. Hafs 001 is `-53.3109 -198.4777 345 550`, Warsh 300 is
/// `-6 0 345 550`). The origin is carried through untouched so the renderer can
/// account for it; only [width] and [height] feed the intrinsic aspect ratio,
/// which is `width / height` — independent of the (possibly negative) origin.
@immutable
class QuranSvgViewBox {
  const QuranSvgViewBox({
    required this.minX,
    required this.minY,
    required this.width,
    required this.height,
  });

  final double minX;
  final double minY;
  final double width;
  final double height;

  /// Intrinsic page aspect ratio. 345 × 550 for every verified KFQC page.
  double get aspectRatio => width / height;

  /// Number of leading characters inspected for the `viewBox` attribute.
  ///
  /// The viewBox always sits on the root `<svg>` tag at the start of the file,
  /// so scanning a whole 600 KB page would be pointless work.
  static const int defaultScanWindow = 4096;

  static final RegExp _viewBoxAttribute =
      RegExp(r'''viewBox\s*=\s*["']([^"']+)["']''', caseSensitive: false);

  /// Parses the `viewBox` attribute from the leading part of [svgSource].
  ///
  /// Returns null — rather than guessing — when the attribute is absent or
  /// malformed, or when width/height are not positive finite numbers.
  /// Handles both whitespace and comma separators.
  static QuranSvgViewBox? tryParse(
    String svgSource, {
    int limit = defaultScanWindow,
  }) {
    if (svgSource.isEmpty || limit <= 0) {
      return null;
    }
    final int end = svgSource.length < limit ? svgSource.length : limit;
    final Match? match =
        _viewBoxAttribute.firstMatch(svgSource.substring(0, end));
    if (match == null) {
      return null;
    }
    final List<String> parts = match
        .group(1)!
        .split(RegExp(r'[\s,]+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.length != 4) {
      return null;
    }

    final double minX = double.tryParse(parts[0]) ?? double.nan;
    final double minY = double.tryParse(parts[1]) ?? double.nan;
    final double width = double.tryParse(parts[2]) ?? double.nan;
    final double height = double.tryParse(parts[3]) ?? double.nan;

    if (!minX.isFinite || !minY.isFinite || !width.isFinite || !height.isFinite) {
      return null;
    }
    if (width <= 0 || height <= 0) {
      return null;
    }
    return QuranSvgViewBox(
      minX: minX,
      minY: minY,
      width: width,
      height: height,
    );
  }
}
