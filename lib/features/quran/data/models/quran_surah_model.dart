import 'package:flutter/foundation.dart';

/// One entry of a riwayah's `surah.json` file.
///
/// Field coverage mirrors the dataset exactly: the seven core fields
/// (`number`, `nameArabic`, `nameEnglish`, `nameTranslation`, `ayahCount`,
/// `pageNumber`) are always present on disk, while `headerPosition` and
/// `juzNumber` are tolerated as absent so the decoder stays forward-compatible.
@immutable
class QuranSurahMetadata {
  const QuranSurahMetadata({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslation,
    required this.ayahCount,
    required this.startPageNumber,
    this.headerPosition,
    this.juzNumber,
  });

  /// Surah number, 1..114.
  final int number;

  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;

  /// Number of ayahs in this surah.
  final int ayahCount;

  /// First Mushaf page on which the surah header appears.
  ///
  /// Maps the dataset's `pageNumber` field; renamed because "page number" is
  /// ambiguous in a per-page reader.
  final int startPageNumber;

  /// Vertical header offset recorded by the dataset, in page units.
  final double? headerPosition;

  final int? juzNumber;
}
