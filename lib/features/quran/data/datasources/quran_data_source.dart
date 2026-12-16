import 'dart:convert';

import '../models/quran_marker_model.dart';
import '../models/quran_page_json_model.dart';
import '../models/quran_page_model.dart';
import '../models/quran_surah_model.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_riwayah.dart';

/// The read contract between [QuranRepository] and the backing store.
///
/// Reads target single files: one SVG, one page JSON, `surah.json` or
/// `markers.json`. No listing, no scanning, no bulk loading — the one bulk
/// exception is deliberate: each `surah.json`/`markers.json` is a single whole
/// file that is cheap to read (~30 KB / a few hundred KB), whereas the 604
/// per-page files must never be touched unless requested by key.
abstract interface class QuranDataSource {
  /// Raw UTF-8 text of the page's `NNN.svg` file.
  Future<String> readPageSvg(QuranPageKey key);

  /// Decoded layout of the page's `NNN.json` file.
  Future<QuranPageLayout> readPageLayout(QuranPageKey key);

  /// The riwayah's decoded `surah.json` (all 114 entries, in file order).
  Future<List<QuranSurahMetadata>> readSurahMetadata(QuranRiwayah riwayah);

  /// The riwayah's decoded `markers.json`, values preserved as stored.
  Future<List<QuranMarker>> readMarkers(QuranRiwayah riwayah);
}

/// UTF-8 codec used for every Quran text file, documented once for the layer.
final Utf8Codec quranTextCodec = const Utf8Codec();
