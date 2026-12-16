import 'package:flutter/foundation.dart';

import 'quran_riwayah.dart';

/// Valid Mushaf page numbers. The KFQC pagination is fixed at 604 pages for
/// both transmissions, so the range lives in exactly one place.
abstract final class QuranPageNumbers {
  /// First page of the Mushaf (Al-Fatihah).
  static const int first = 1;

  /// Last page of the Mushaf.
  static const int last = 604;

  /// Whether [pageNumber] falls inside the valid range.
  static bool isValid(int pageNumber) {
    return pageNumber >= first && pageNumber <= last;
  }
}

/// Identity of a single Mushaf page: which transmission *and* which number.
///
/// The pair is the cache key everywhere in the data layer, so
/// `(Hafs, 1)` can never collide with `(Warsh, 1)`. The constructor asserts
/// the range in debug builds; the repository and data source additionally
/// validate at runtime with typed errors.
@immutable
class QuranPageKey {
  const QuranPageKey({
    required this.riwayah,
    required this.pageNumber,
  }) : assert(
          pageNumber >= QuranPageNumbers.first &&
              pageNumber <= QuranPageNumbers.last,
          'Page number must be between '
          '${QuranPageNumbers.first} and ${QuranPageNumbers.last}.',
        );

  final QuranRiwayah riwayah;
  final int pageNumber;

  /// Zero-padded file stem used by the dataset, e.g. `001`, `300`, `604`.
  String get fileStem => pageNumber.toString().padLeft(3, '0');

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranPageKey &&
            other.riwayah == riwayah &&
            other.pageNumber == pageNumber);
  }

  @override
  int get hashCode => Object.hash(riwayah, pageNumber);

  @override
  String toString() =>
      'QuranPageKey(${riwayah.displayName}, ${pageNumber.toString().padLeft(3, '0')})';
}
