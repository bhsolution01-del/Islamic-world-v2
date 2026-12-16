import 'dart:convert';

import '../../../../core/storage/app_storage.dart';
import '../../domain/models/quran_ayah_reference.dart';
import '../../domain/models/quran_bookmark.dart';
import '../../domain/models/quran_riwayah.dart';

/// Storage for Quran bookmarks using the existing [AppStorage] seam.
///
/// Each bookmark is stored as a separate JSON entry keyed by its ID.
/// A master index list tracks all bookmark IDs for efficient listing.
class QuranBookmarkStorage {
  QuranBookmarkStorage(this._storage);

  final AppStorage _storage;

  static const String _indexKey = 'quran.bookmarks.index';

  /// Loads all bookmarks, sorted by creation date (newest first).
  Future<List<QuranBookmark>> loadAll() async {
    final String? indexJson = _storage.readString(_indexKey);
    if (indexJson == null) return <QuranBookmark>[];

    final List<dynamic> ids = jsonDecode(indexJson) as List<dynamic>;
    final List<QuranBookmark> bookmarks = <QuranBookmark>[];

    for (final String id in ids.cast<String>()) {
      final String? bookmarkJson = _storage.readString(QuranBookmarkKeys.keyFor(id));
      if (bookmarkJson != null) {
        try {
          bookmarks.add(_decodeBookmark(bookmarkJson));
        } catch (_) {
          // Skip corrupted entries
        }
      }
    }

    // Sort newest first
    bookmarks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return bookmarks;
  }

  /// Loads bookmarks filtered by riwayah.
  Future<List<QuranBookmark>> loadByRiwayah(QuranRiwayah riwayah) async {
    final List<QuranBookmark> all = await loadAll();
    return all.where((b) => b.riwayah == riwayah).toList();
  }

  /// Loads a single bookmark by ID.
  Future<QuranBookmark?> load(String id) async {
    final String? json = _storage.readString(QuranBookmarkKeys.keyFor(id));
    if (json == null) return null;
    return _decodeBookmark(json);
  }

  /// Saves a bookmark. Prevents duplicates by ID.
  Future<void> save(QuranBookmark bookmark) async {
    final String? indexJson = _storage.readString(_indexKey);
    final List<String> ids = indexJson != null
        ? (jsonDecode(indexJson) as List<dynamic>).cast<String>()
        : <String>[];

    if (!ids.contains(bookmark.id)) {
      ids.add(bookmark.id);
      await _storage.writeString(_indexKey, jsonEncode(ids));
    }

    await _storage.writeString(
      QuranBookmarkKeys.keyFor(bookmark.id),
      _encodeBookmark(bookmark),
    );
  }

  /// Removes a bookmark by ID.
  Future<void> remove(String id) async {
    final String? indexJson = _storage.readString(_indexKey);
    if (indexJson == null) return;

    final List<String> ids = (jsonDecode(indexJson) as List<dynamic>).cast<String>();
    ids.remove(id);

    await Future.wait<void>([
      _storage.writeString(_indexKey, jsonEncode(ids)),
      _storage.remove(QuranBookmarkKeys.keyFor(id)),
    ]);
  }

  /// Clears all bookmarks.
  Future<void> clearAll() async {
    final String? indexJson = _storage.readString(_indexKey);
    if (indexJson == null) return;

    final List<String> ids = (jsonDecode(indexJson) as List<dynamic>).cast<String>();
    final List<Future<void>> removals = ids.map(_storage.remove).toList();
    removals.add(_storage.remove(_indexKey));
    await Future.wait<void>(removals);
  }

  /// Checks if a bookmark with the same location already exists.
  Future<bool> existsAtLocation({
    required QuranRiwayah riwayah,
    required int pageNumber,
    QuranAyahReference? ayahReference,
  }) async {
    final List<QuranBookmark> all = await loadAll();
    return all.any((b) =>
        b.riwayah == riwayah &&
        b.pageNumber == pageNumber &&
        b.ayahReference == ayahReference);
  }

  QuranBookmark _decodeBookmark(String json) {
    final Map<String, dynamic> map = jsonDecode(json) as Map<String, dynamic>;
    return QuranBookmark(
      id: map['id'] as String,
      riwayah: quranRiwayahFromToken(map['riwayah'] as String),
      pageNumber: map['pageNumber'] as int,
      ayahReference: map['ayahReference'] != null
          ? _decodeAyahReference(map['ayahReference'] as Map<String, dynamic>)
          : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
      note: map['note'] as String?,
    );
  }

  String _encodeBookmark(QuranBookmark bookmark) {
    final Map<String, dynamic> map = <String, dynamic>{
      'id': bookmark.id,
      'riwayah': bookmark.riwayah.name,
      'pageNumber': bookmark.pageNumber,
      'createdAt': bookmark.createdAt.toIso8601String(),
    };
    if (bookmark.ayahReference != null) {
      map['ayahReference'] = _encodeAyahReference(bookmark.ayahReference!);
    }
    if (bookmark.note != null) {
      map['note'] = bookmark.note;
    }
    return jsonEncode(map);
  }

  QuranAyahReference _decodeAyahReference(Map<String, dynamic> map) {
    return QuranAyahReference(
      riwayah: quranRiwayahFromToken(map['riwayah'] as String),
      surahNumber: map['surahNumber'] as int,
      ayahNumber: map['ayahNumber'] as int,
      pageNumber: map['pageNumber'] as int,
    );
  }

  Map<String, dynamic> _encodeAyahReference(QuranAyahReference ref) {
    return <String, dynamic>{
      'riwayah': ref.riwayah.name,
      'surahNumber': ref.surahNumber,
      'ayahNumber': ref.ayahNumber,
      'pageNumber': ref.pageNumber,
    };
  }
}