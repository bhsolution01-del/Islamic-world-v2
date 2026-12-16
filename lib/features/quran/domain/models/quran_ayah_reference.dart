import 'package:flutter/foundation.dart';

import 'quran_riwayah.dart';

/// A reference to a specific Quranic ayah in a specific riwayah.
///
/// This is the canonical identity for ayah-level interactions (selection,
/// playback, bookmarking, sharing). It never contains fabricated text — only
/// the structural coordinates that the KFQC dataset provides.
@immutable
class QuranAyahReference {
  const QuranAyahReference({
    required this.riwayah,
    required this.surahNumber,
    required this.ayahNumber,
    required this.pageNumber,
  }) : assert(surahNumber >= 1 && surahNumber <= 114, 'surahNumber must be 1..114'),
       assert(ayahNumber >= 1, 'ayahNumber must be >= 1'),
       assert(pageNumber >= QuranPageNumbers.first && pageNumber <= QuranPageNumbers.last,
           'pageNumber must be 1..604');

  final QuranRiwayah riwayah;
  final int surahNumber;
  final int ayahNumber;
  final int pageNumber;

  /// Whether this ayah is known to continue onto the next page (Warsh 4:44,
  /// 20:86, 24:36, 24:42). The dataset records the ayah on both pages.
  bool get isContinuationAyah {
    if (riwayah != QuranRiwayah.warsh) return false;
    return switch (surahNumber) {
      4 => ayahNumber == 44,
      20 => ayahNumber == 86,
      24 => ayahNumber == 36 || ayahNumber == 42,
      _ => false,
    };
  }

  /// A compact string like "2:255" for display/logging.
  String get shortReference => '$surahNumber:$ayahNumber';

  /// A human-readable string like "Al-Baqarah 255".
  String get displayReference => '$shortReference (p. $pageNumber)';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranAyahReference &&
            other.riwayah == riwayah &&
            other.surahNumber == surahNumber &&
            other.ayahNumber == ayahNumber &&
            other.pageNumber == pageNumber);
  }

  @override
  int get hashCode =>
      Object.hash(riwayah, surahNumber, ayahNumber, pageNumber);

  @override
  String toString() =>
      'QuranAyahReference(${riwayah.displayName} $surahNumber:$ayahNumber p.$pageNumber)';
}

/// Valid Mushaf page numbers (re-exported for convenience).
abstract final class QuranPageNumbers {
  static const int first = 1;
  static const int last = 604;

  static bool isValid(int pageNumber) {
    return pageNumber >= first && pageNumber <= last;
  }
}