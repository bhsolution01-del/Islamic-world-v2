import '../models/quran_marker_model.dart';
import '../models/quran_page_json_model.dart';
import '../models/quran_surah_model.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/quran_errors.dart';
import 'quran_scalar_readers.dart';

/// Decodes `surah.json` into a list of [QuranSurahMetadata].
///
/// The dataset stores a top-level JSON array. Missing entries are an error —
/// a `surah.json` with unknown content is safer to reject than to truncate.
/// The seven core fields are required; `headerPosition` and `juzNumber` are
/// tolerated as absent so newer dataset revisions keep decoding.
List<QuranSurahMetadata> decodeSurahMetadataList(
  dynamic json, {
  required String pathForErrors,
}) {
  if (json is! List<dynamic>) {
    throw MalformedQuranDataException(
      what: 'surah metadata list',
      path: pathForErrors,
      cause: 'expected a top-level JSON array, got ${json.runtimeType}',
    );
  }
  final List<QuranSurahMetadata> result = <QuranSurahMetadata>[];
  for (int index = 0; index < json.length; index++) {
    final dynamic entry = json[index];
    if (entry is! Map<String, dynamic>) {
      throw MalformedQuranDataException(
        what: 'surah metadata entry #$index',
        path: pathForErrors,
        cause: 'expected a JSON object, got ${entry.runtimeType}',
      );
    }
    result.add(_decodeSurahMetadata(entry, index, pathForErrors));
  }
  return result;
}

QuranSurahMetadata _decodeSurahMetadata(
  Map<String, dynamic> json,
  int index,
  String path,
) {
  String Function(String) where = (String field) =>
      'surah metadata entry #$index field "$field"';
  return QuranSurahMetadata(
    number: requireQuranInt(json, 'number', where, path),
    nameArabic: requireQuranString(json, 'nameArabic', where, path),
    nameEnglish: requireQuranString(json, 'nameEnglish', where, path),
    nameTranslation: requireQuranString(json, 'nameTranslation', where, path),
    ayahCount: requireQuranInt(json, 'ayahCount', where, path),
    startPageNumber: requireQuranInt(json, 'pageNumber', where, path),
    headerPosition: optionalQuranDouble(json, 'headerPosition'),
    juzNumber: optionalQuranInt(json, 'juzNumber'),
  );
}

/// Decodes a per-page `NNN.json` array into [QuranAyahBox] entries.
///
/// Entries are recorded in dataset order with their `polygon` value preserved
/// exactly. Repeated `surah:ayah` entries — including ones that also exist on
/// an adjacent page — are kept verbatim; merging page-spanning ayahs is
/// explicitly out of scope for Part 2A.
List<QuranAyahBox> decodeAyahBoxList(
  dynamic json, {
  required String pathForErrors,
}) {
  if (json is! List<dynamic>) {
    throw MalformedQuranDataException(
      what: 'page ayah list',
      path: pathForErrors,
      cause: 'expected a top-level JSON array, got ${json.runtimeType}',
    );
  }
  final List<QuranAyahBox> result = <QuranAyahBox>[];
  for (int index = 0; index < json.length; index++) {
    final dynamic entry = json[index];
    if (entry is! Map<String, dynamic>) {
      throw MalformedQuranDataException(
        what: 'page ayah entry #$index',
        path: pathForErrors,
        cause: 'expected a JSON object, got ${entry.runtimeType}',
      );
    }
    result.add(_decodeAyahBox(entry, index, pathForErrors));
  }
  return result;
}

QuranAyahBox _decodeAyahBox(
  Map<String, dynamic> json,
  int index,
  String path,
) {
  String Function(String) where = (String field) =>
      'page ayah entry #$index field "$field"';
  return QuranAyahBox(
    surahNumber: requireQuranInt(json, 'surahNumber', where, path),
    ayahNumber: requireQuranInt(json, 'ayahNumber', where, path),
    x: requireQuranDouble(json, 'x', where, path),
    y: requireQuranDouble(json, 'y', where, path),
    polygonSource: requireQuranString(json, 'polygon', where, path),
  );
}

/// Decodes `markers.json` into a list of [QuranMarker], preserving every value.
List<QuranMarker> decodeMarkerList(
  dynamic json, {
  required String pathForErrors,
}) {
  if (json is! List<dynamic>) {
    throw MalformedQuranDataException(
      what: 'marker list',
      path: pathForErrors,
      cause: 'expected a top-level JSON array, got ${json.runtimeType}',
    );
  }
  final List<QuranMarker> result = <QuranMarker>[];
  for (int index = 0; index < json.length; index++) {
    final dynamic entry = json[index];
    if (entry is! Map<String, dynamic>) {
      throw MalformedQuranDataException(
        what: 'marker entry #$index',
        path: pathForErrors,
        cause: 'expected a JSON object, got ${entry.runtimeType}',
      );
    }
    result.add(_decodeMarker(entry, index, pathForErrors));
  }
  return result;
}

QuranMarker _decodeMarker(
  Map<String, dynamic> json,
  int index,
  String path,
) {
  String Function(String) where = (String field) =>
      'marker entry #$index field "$field"';
  return QuranMarker(
    pageNumber: requireQuranInt(json, 'page', where, path),
    ayahNumber: requireQuranInt(json, 'ayah', where, path),
    x: requireQuranDouble(json, 'x', where, path),
    y: requireQuranDouble(json, 'y', where, path),
  );
}

/// Wraps decoded [QuranAyahBox] entries with their page identity.
QuranPageLayout pageLayoutFromBoxes(
  QuranPageKey key,
  List<QuranAyahBox> boxes,
) {
  return QuranPageLayout(key: key, ayahBoxes: boxes);
}
