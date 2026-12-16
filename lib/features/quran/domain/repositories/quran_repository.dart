import '../../data/models/quran_marker_model.dart';
import '../../data/models/quran_page_json_model.dart';
import '../../data/models/quran_page_model.dart';
import '../../data/models/quran_surah_model.dart';
import '../models/quran_page_key.dart';
import '../models/quran_riwayah.dart';
import '../models/quran_ayah_reference.dart';

/// The Quran feature's single doorway to Mushaf data.
///
/// Every method takes the riwayah explicitly — the data layer keeps no global
/// "current riwayah" state, so Hafs and Warsh can never be mixed up. Errors
/// surface as [QuranException] subtypes; in particular there is never a silent
/// cross-transmission fallback.
abstract interface class QuranRepository {
  /// Loads one fully decoded Mushaf page: validated key, raw SVG text and the
  /// decoded JSON layout. May serve a cached copy.
  Future<QuranPage> getPage(QuranRiwayah riwayah, int pageNumber);

  /// Returns only the raw UTF-8 SVG text of a page.
  Future<String> getPageSvg(QuranRiwayah riwayah, int pageNumber);

  /// Returns only the decoded JSON layout of a page.
  Future<QuranPageLayout> getPageLayout(QuranRiwayah riwayah, int pageNumber);

  /// Returns the 114-entry surah metadata list for a riwayah.
  ///
  /// Kept in a small memory cache after the first read (it is ~30 KB), while
  /// markers are re-read on demand.
  Future<List<QuranSurahMetadata>> getSurahMetadata(QuranRiwayah riwayah);

  /// Returns the full markers list for a riwayah, values preserved as stored.
  Future<List<QuranMarker>> getMarkers(QuranRiwayah riwayah);

  /// Returns the ayah boxes for a specific page.
  Future<List<QuranAyahBox>> getPageAyahBoxes(QuranRiwayah riwayah, int pageNumber);

  /// Finds the ayah box for a specific ayah on a specific page.
  ///
  /// Returns null if the ayah is not on that page (may be on adjacent page
  /// for continuation ayahs in Warsh).
  Future<QuranAyahBox?> findAyahBoxOnPage(
    QuranRiwayah riwayah,
    int pageNumber,
    int surahNumber,
    int ayahNumber,
  );

  /// Finds all pages containing a specific ayah.
  ///
  /// For most ayahs this returns a single page. For Warsh continuation ayahs
  /// (4:44, 20:86, 24:36, 24:42) it returns two pages.
  Future<List<int>> findPagesForAyah(
    QuranRiwayah riwayah,
    int surahNumber,
    int ayahNumber,
  );

  /// Loads a page into the cache without using it.
  ///
  /// Only the requested page is read; callers that want neighbours pass them
  /// explicitly — at most via [preloadNeighbour] — so memory stays bounded.
  Future<void> preloadPage(QuranRiwayah riwayah, int pageNumber);

  /// Loads the page after [key] into the cache when it exists (page + 1).
  ///
  /// Does nothing past page 604 instead of wrapping or failing.
  Future<void> preloadNeighbour(QuranPageKey key);

  /// Empties the page cache.
  void clearCache();

  /// A snapshot of the keys currently held by the page cache.
  List<QuranPageKey> get cachedKeys;
}
