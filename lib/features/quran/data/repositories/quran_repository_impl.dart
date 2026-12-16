import '../cache/quran_page_lru_cache.dart';
import '../datasources/quran_data_source.dart';
import '../models/quran_marker_model.dart';
import '../models/quran_page_json_model.dart';
import '../models/quran_page_model.dart';
import '../models/quran_surah_model.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_riwayah.dart';
import '../../domain/models/quran_ayah_reference.dart';
import '../../domain/quran_errors.dart';
import '../../domain/repositories/quran_repository.dart';

/// The production [QuranRepository]: validation, a 3-page LRU cache and a
/// small surah-metadata cache over a [QuranDataSource].
///
/// Page numbers are re-validated here even though the key constructor asserts
/// in debug: asserts vanish in release, and the public API must stay total.
/// Cache policy: [getPage] caches full pages (SVG + layout); metadata reads
/// cache the 114-entry surah list because it is a common lookup and ~30 KB.
/// Markers stay uncached — they are large and read rarely.
class QuranRepositoryImpl implements QuranRepository {
  QuranRepositoryImpl({
    required QuranDataSource dataSource,
    QuranPageLruCache? pageCache,
  })  : _dataSource = dataSource,
        _pageCache = pageCache ?? QuranPageLruCache(capacity: maxCachedPages);

  /// Hard ceiling for in-memory pages.
  static const int maxCachedPages = 3;

  final QuranDataSource _dataSource;
  final QuranPageLruCache _pageCache;

  /// Surah metadata per riwayah. Two tiny lists, kept separately.
  final Map<QuranRiwayah, List<QuranSurahMetadata>> _surahCache =
      <QuranRiwayah, List<QuranSurahMetadata>>{};

  QuranPageKey _requireValidKey(QuranRiwayah riwayah, int pageNumber) {
    if (!QuranPageNumbers.isValid(pageNumber)) {
      throw InvalidPageNumberException(pageNumber);
    }
    return QuranPageKey(riwayah: riwayah, pageNumber: pageNumber);
  }

  @override
  Future<QuranPage> getPage(QuranRiwayah riwayah, int pageNumber) async {
    final QuranPageKey key = _requireValidKey(riwayah, pageNumber);
    final QuranPage? cached = _pageCache.get(key);
    if (cached != null) {
      return cached;
    }
    final String svg = await _dataSource.readPageSvg(key);
    final QuranPageLayout layout = await _dataSource.readPageLayout(key);
    final QuranPage page = QuranPage(key: key, svgContent: svg, layout: layout);
    _pageCache.put(page);
    return page;
  }

  @override
  Future<String> getPageSvg(QuranRiwayah riwayah, int pageNumber) async {
    final QuranPageKey key = _requireValidKey(riwayah, pageNumber);
    final QuranPage? cached = _pageCache.get(key);
    if (cached != null) {
      return cached.svgContent;
    }
    return _dataSource.readPageSvg(key);
  }

  @override
  Future<QuranPageLayout> getPageLayout(
    QuranRiwayah riwayah,
    int pageNumber,
  ) async {
    final QuranPageKey key = _requireValidKey(riwayah, pageNumber);
    final QuranPage? cached = _pageCache.get(key);
    if (cached != null) {
      return cached.layout;
    }
    return _dataSource.readPageLayout(key);
  }

  @override
  Future<List<QuranSurahMetadata>> getSurahMetadata(
    QuranRiwayah riwayah,
  ) async {
    final List<QuranSurahMetadata>? cached = _surahCache[riwayah];
    if (cached != null) {
      return cached;
    }
    final List<QuranSurahMetadata> list =
        await _dataSource.readSurahMetadata(riwayah);
    if (list.length != 114) {
      throw MalformedQuranDataException(
        what: 'surah metadata list',
        path: riwayah.rootDirectoryName,
        cause: 'expected 114 entries, got ${list.length}',
      );
    }
    _surahCache[riwayah] = list;
    return list;
  }

  @override
  Future<List<QuranMarker>> getMarkers(QuranRiwayah riwayah) {
    return _dataSource.readMarkers(riwayah);
  }

  @override
  Future<List<QuranAyahBox>> getPageAyahBoxes(
    QuranRiwayah riwayah,
    int pageNumber,
  ) async {
    final QuranPageLayout layout = await getPageLayout(riwayah, pageNumber);
    return layout.ayahBoxes;
  }

  @override
  Future<QuranAyahBox?> findAyahBoxOnPage(
    QuranRiwayah riwayah,
    int pageNumber,
    int surahNumber,
    int ayahNumber,
  ) async {
    final List<QuranAyahBox> boxes = await getPageAyahBoxes(riwayah, pageNumber);
    for (final QuranAyahBox box in boxes) {
      if (box.surahNumber == surahNumber && box.ayahNumber == ayahNumber) {
        return box;
      }
    }
    return null;
  }

  @override
  Future<List<int>> findPagesForAyah(
    QuranRiwayah riwayah,
    int surahNumber,
    int ayahNumber,
  ) async {
    final List<int> pages = <int>[];
    final List<QuranSurahMetadata> surahs = await getSurahMetadata(riwayah);
    final QuranSurahMetadata? surah = surahs
        .where((s) => s.number == surahNumber)
        .firstOrNull;
    if (surah == null) return pages;

    // Check the surah's start page and a few pages after
    // (most ayahs are on the same page or the next page)
    final int startPage = surah.startPageNumber;
    final int endPage = (startPage + 3).clamp(1, QuranPageNumbers.last);

    for (int page = startPage; page <= endPage; page++) {
      final QuranAyahBox? box = await findAyahBoxOnPage(
        riwayah,
        page,
        surahNumber,
        ayahNumber,
      );
      if (box != null) {
        pages.add(page);
      }
    }
    return pages;
  }

  @override
  Future<void> preloadPage(QuranRiwayah riwayah, int pageNumber) async {
    await getPage(riwayah, pageNumber);
  }

  @override
  Future<void> preloadNeighbour(QuranPageKey key) async {
    final int next = key.pageNumber + 1;
    if (!QuranPageNumbers.isValid(next)) {
      return;
    }
    await preloadPage(key.riwayah, next);
  }

  @override
  void clearCache() {
    _pageCache.clear();
  }

  @override
  List<QuranPageKey> get cachedKeys => _pageCache.keys.toList(growable: false);
}
