import 'package:flutter/foundation.dart';

import 'quran_riwayah.dart';

/// A persisted Quran reading position: which riwayah and which page.
///
/// The canonical Mushaf has 604 pages for both transmissions, so the page
/// number is always valid when it comes from storage (the repository validates
/// on read). This is a lightweight value object — no database, no extra
/// dependencies.
@immutable
class QuranReadingPosition {
  const QuranReadingPosition({
    required this.riwayah,
    required this.pageNumber,
  });

  final QuranRiwayah riwayah;
  final int pageNumber;

  /// Default position for a first-time reader: Hafs page 1.
  static const QuranReadingPosition initial = QuranReadingPosition(
    riwayah: QuranRiwayah.hafs,
    pageNumber: 1,
  );

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranReadingPosition &&
            other.riwayah == riwayah &&
            other.pageNumber == pageNumber);
  }

  @override
  int get hashCode => Object.hash(riwayah, pageNumber);

  @override
  String toString() =>
      'QuranReadingPosition(${riwayah.displayName}, page $pageNumber)';
}