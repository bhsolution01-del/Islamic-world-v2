import 'package:flutter/foundation.dart';

/// One entry of a riwayah's `markers.json` file.
///
/// Coordinates are preserved byte-for-byte from the dataset. The data layer
/// never invents, repairs or repositions marker values — and the brief notes
/// that not every Warsh marker is visually reliable, so callers must not treat
/// them as ground truth for rendering.
@immutable
class QuranMarker {
  const QuranMarker({
    required this.pageNumber,
    required this.ayahNumber,
    required this.x,
    required this.y,
  });

  final int pageNumber;
  final int ayahNumber;
  final double x;
  final double y;
}
