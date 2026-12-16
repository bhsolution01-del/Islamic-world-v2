import 'dart:convert';
import 'dart:io';

import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_riwayah.dart';
import '../../domain/quran_errors.dart';
import '../mappers/quran_json_mappers.dart';
import '../models/quran_marker_model.dart';
import '../models/quran_page_json_model.dart';
import '../models/quran_surah_model.dart';
import 'quran_data_source.dart';

/// Reads the development dataset at the project-root `quran/` directory.
///
/// Layout (verified on disk, read-only):
///   `<root>/<hafs-kfqc|warsh-kfqc>/svg/NNN.svg`
///   `<root>/<hafs-kfqc|warsh-kfqc>/json/NNN.json`
///   `<root>/<hafs-kfqc|warsh-kfqc>/json/{surah,markers}.json`
///
/// Files are opened on demand and only by explicit key — this class never
/// scans directories and never reads more than the requested file(s). Path
/// depth is validated, so `..` can never appear in a resolved path: page
/// numbers are range-checked and riwayah names come solely from the enum.
class LocalQuranDataSource implements QuranDataSource {
  LocalQuranDataSource({required this.quranRootPath});

  /// Absolute or relative path of the `quran/` directory.
  final String quranRootPath;

  String _join(String first, String second, [String? third, String? fourth]) {
    final StringBuffer buffer = StringBuffer(first);
    for (final String? part in <String?>[second, third, fourth]) {
      if (part == null) {
        continue;
      }
      if (!buffer.toString().endsWith(Platform.pathSeparator)) {
        buffer.write(Platform.pathSeparator);
      }
      buffer.write(part);
    }
    return buffer.toString();
  }

  void _checkKey(QuranPageKey key) {
    if (!QuranPageNumbers.isValid(key.pageNumber)) {
      throw InvalidPageNumberException(key.pageNumber);
    }
  }

  String _svgPath(QuranPageKey key) {
    _checkKey(key);
    return _join(
      quranRootPath,
      key.riwayah.rootDirectoryName,
      'svg',
      '${key.fileStem}.svg',
    );
  }

  String _pageJsonPath(QuranPageKey key) {
    _checkKey(key);
    return _join(
      quranRootPath,
      key.riwayah.rootDirectoryName,
      'json',
      '${key.fileStem}.json',
    );
  }

  String _surahPath(QuranRiwayah riwayah) {
    return _join(quranRootPath, riwayah.rootDirectoryName, 'json', 'surah.json');
  }

  String _markersPath(QuranRiwayah riwayah) {
    return _join(
      quranRootPath,
      riwayah.rootDirectoryName,
      'json',
      'markers.json',
    );
  }

  @override
  Future<String> readPageSvg(QuranPageKey key) async {
    final String path = _svgPath(key);
    final File file = File(path);
    if (!await file.exists()) {
      throw PageSvgMissingException(
        riwayah: key.riwayah,
        pageNumber: key.pageNumber,
        path: path,
      );
    }
    final List<int> bytes = await file.readAsBytes();
    return quranTextCodec.decode(bytes);
  }

  @override
  Future<QuranPageLayout> readPageLayout(QuranPageKey key) async {
    final String path = _pageJsonPath(key);
    final dynamic json = await _readJsonArray(path, 'page ayah list', () {
      return PageJsonMissingException(
        riwayah: key.riwayah,
        pageNumber: key.pageNumber,
        path: path,
      );
    });
    return pageLayoutFromBoxes(
      key,
      decodeAyahBoxList(json, pathForErrors: path),
    );
  }

  @override
  Future<List<QuranSurahMetadata>> readSurahMetadata(
    QuranRiwayah riwayah,
  ) async {
    final String path = _surahPath(riwayah);
    final dynamic json = await _readJsonArray(path, 'surah metadata list', () {
      return SurahMetadataMissingException(riwayah: riwayah, path: path);
    });
    return decodeSurahMetadataList(json, pathForErrors: path);
  }

  @override
  Future<List<QuranMarker>> readMarkers(QuranRiwayah riwayah) async {
    final String path = _markersPath(riwayah);
    final dynamic json = await _readJsonArray(path, 'marker list', () {
      return MarkersMissingException(riwayah: riwayah, path: path);
    });
    return decodeMarkerList(json, pathForErrors: path);
  }

  /// Reads a whole JSON file as text and decodes it, mapping the two failure
  /// modes to typed errors: missing file via [onMissing], everything else
  /// (unreadable bytes, invalid JSON, non-array root) via
  /// [MalformedQuranDataException].
  Future<List<dynamic>> _readJsonArray(
    String path,
    String what,
    QuranException Function() onMissing,
  ) async {
    final File file = File(path);
    if (!await file.exists()) {
      throw onMissing();
    }
    late final String text;
    final List<int> bytes = await file.readAsBytes();
    try {
      text = quranTextCodec.decode(bytes);
    } on FormatException catch (e) {
      throw MalformedQuranDataException(
        what: what,
        path: path,
        cause: 'file is not valid UTF-8 (${e.message})',
      );
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException catch (e) {
      throw MalformedQuranDataException(
        what: what,
        path: path,
        cause: 'invalid JSON (${e.message})',
      );
    }
    if (decoded is! List<dynamic>) {
      throw MalformedQuranDataException(
        what: what,
        path: path,
        cause: 'expected a top-level JSON array, got ${decoded.runtimeType}',
      );
    }
    return decoded;
  }
}
