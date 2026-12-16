import 'package:flutter/foundation.dart';

/// Data contract for the Home "next prayer" section.
///
/// The prayer feature will populate this model once prayer times are computed
/// locally. Part 0 only defines the boundary so the Home screen can be laid out
/// without inventing any prayer data.
@immutable
class NextPrayerInfo {
  const NextPrayerInfo({
    required this.name,
    required this.time,
    required this.remaining,
  });

  /// e.g. "Asr".
  final String name;

  /// The prayer time itself.
  final DateTime time;

  /// Time remaining until [time].
  final Duration remaining;
}

/// Data contract for the Home "continue reading" section.
///
/// The Quran feature will populate this model from the locally stored reading
/// position. No Quran content is fabricated in Part 0.
@immutable
class ContinueReadingInfo {
  const ContinueReadingInfo({
    required this.surahName,
    required this.surahNameArabic,
    required this.ayahNumber,
    required this.pageNumber,
  });

  final String surahName;
  final String surahNameArabic;
  final int ayahNumber;
  final int pageNumber;
}
