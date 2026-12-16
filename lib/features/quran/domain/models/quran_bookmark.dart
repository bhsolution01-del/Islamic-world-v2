import 'package:flutter/foundation.dart';
import 'quran_page_key.dart';

import 'quran_riwayah.dart';
import 'quran_ayah_reference.dart';

/// A user-created bookmark in the Quran.
///
/// Can mark either a page or a specific ayah. The ayah reference is optional
/// — when present it indicates a more precise bookmark location.
@immutable
class QuranBookmark {
  const QuranBookmark({
    required this.id,
    required this.riwayah,
    required this.pageNumber,
    this.ayahReference,
    required this.createdAt,
    this.note,
  }) : assert(pageNumber >= QuranPageNumbers.first && pageNumber <= QuranPageNumbers.last);

  /// Stable identifier for this bookmark (UUID v4 recommended).
  final String id;

  final QuranRiwayah riwayah;
  final int pageNumber;

  /// Optional precise ayah reference. When null, this is a page-level bookmark.
  final QuranAyahReference? ayahReference;

  /// When this bookmark was created.
  final DateTime createdAt;

  /// Optional user note.
  final String? note;

  /// Whether this bookmark points to a specific ayah.
  bool get isAyahBookmark => ayahReference != null;

  /// A short display string like "p. 300" or "2:255 (p. 300)".
  String get displayText => isAyahBookmark
      ? ayahReference!.displayReference
      : 'Page $pageNumber';

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranBookmark && other.id == id);
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() =>
      'QuranBookmark(id: $id, ${riwayah.displayName} ${displayText})';
}

/// Keys used to persist bookmarks in [AppStorage].
abstract final class QuranBookmarkKeys {
  static const String prefix = 'quran.bookmarks.';
  static String keyFor(String id) => '$prefix$id';
}