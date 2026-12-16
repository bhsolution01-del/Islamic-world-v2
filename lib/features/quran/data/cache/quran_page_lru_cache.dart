import 'dart:collection';

import '../../domain/models/quran_page_key.dart';
import '../models/quran_page_model.dart';

/// A 3-slot least-recently-used page cache keyed by [QuranPageKey].
///
/// Because the key carries the riwayah, Hafs page 1 and Warsh page 1 occupy
/// distinct slots by construction. [LinkedHashMap] maintains insertion order,
/// so eviction is a single `remove(keys.first)` on overflow — no timestamps,
/// no heap, no packages. `get` re-inserts the entry to mark it most recent.
class QuranPageLruCache {
  QuranPageLruCache({this.capacity = 3}) : assert(capacity > 0);

  /// Maximum number of pages held. Fixed at 3 by the repository.
  final int capacity;

  final LinkedHashMap<QuranPageKey, QuranPage> _entries =
      LinkedHashMap<QuranPageKey, QuranPage>();

  int get length => _entries.length;
  bool get isEmpty => _entries.isEmpty;
  Iterable<QuranPageKey> get keys => _entries.keys;

  /// Returns the cached page and promotes it to most-recently-used.
  QuranPage? get(QuranPageKey key) {
    final QuranPage? page = _entries.remove(key);
    if (page != null) {
      _entries[key] = page;
    }
    return page;
  }

  /// Stores [page], evicting the least-recently-used entries past [capacity].
  void put(QuranPage page) {
    _entries.remove(page.key);
    _entries[page.key] = page;
    while (_entries.length > capacity) {
      _entries.remove(_entries.keys.first);
    }
  }

  void clear() => _entries.clear();
}
