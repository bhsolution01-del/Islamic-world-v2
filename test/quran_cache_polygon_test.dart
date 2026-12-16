import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/data/cache/quran_page_lru_cache.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';

QuranPage page(QuranRiwayah riwayah, int pageNumber, [String svg = 'svg']) {
  final QuranPageKey key = QuranPageKey(riwayah: riwayah, pageNumber: pageNumber);
  return QuranPage(
    key: key,
    svgContent: svg,
    layout: QuranPageLayout(key: key, ayahBoxes: const <QuranAyahBox>[]),
  );
}

void main() {
  group('QuranPageLruCache', () {
    test('never grows beyond three pages', () {
      final QuranPageLruCache cache = QuranPageLruCache();
      cache.put(page(QuranRiwayah.hafs, 1));
      cache.put(page(QuranRiwayah.hafs, 2));
      cache.put(page(QuranRiwayah.hafs, 3));
      cache.put(page(QuranRiwayah.hafs, 4));
      expect(cache.length, lessThanOrEqualTo(3));
    });

    test('evicts the least-recently-used entry', () {
      final QuranPageLruCache cache = QuranPageLruCache();
      cache.put(page(QuranRiwayah.hafs, 1));
      cache.put(page(QuranRiwayah.hafs, 2));
      cache.put(page(QuranRiwayah.hafs, 3));
      // Touch page 1 so page 2 becomes the eviction candidate.
      cache.get(const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 1));
      cache.put(page(QuranRiwayah.hafs, 4));

      expect(
        cache.get(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 2),
        ),
        isNull,
      );
      expect(
        cache.get(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 1),
        ),
        isNotNull,
      );
      expect(
        cache.get(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 3),
        ),
        isNotNull,
      );
      expect(
        cache.get(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 4),
        ),
        isNotNull,
      );
    });

    test('distinguishes Hafs page 1 from Warsh page 1', () {
      final QuranPageLruCache cache = QuranPageLruCache();
      cache.put(page(QuranRiwayah.hafs, 1, 'hafs-svg'));
      cache.put(page(QuranRiwayah.warsh, 1, 'warsh-svg'));

      expect(
        cache
            .get(const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 1))!
            .svgContent,
        'hafs-svg',
      );
      expect(
        cache
            .get(
              const QuranPageKey(riwayah: QuranRiwayah.warsh, pageNumber: 1),
            )!
            .svgContent,
        'warsh-svg',
      );
    });

    test('clear empties the cache', () {
      final QuranPageLruCache cache = QuranPageLruCache();
      cache.put(page(QuranRiwayah.hafs, 1));
      cache.clear();
      expect(cache.isEmpty, isTrue);
      expect(cache.keys, isEmpty);
    });

    test('get returns null for absent keys', () {
      final QuranPageLruCache cache = QuranPageLruCache();
      expect(
        cache.get(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 300),
        ),
        isNull,
      );
    });
  });

  group('QuranPolygon', () {
    test('point-list sources parse into coordinates', () {
      final List<QuranPoint>? points = QuranPolygon.parsePointList(
        '181.08,18.31 57.54,18.31 57.54,48.94 181.08,48.94',
      );
      expect(points, isNotNull);
      expect(points, hasLength(4));
      expect(points!.first.x, closeTo(181.08, 1e-9));
      expect(points.first.y, closeTo(18.31, 1e-9));
    });

    test('path-style sources are preserved, not parsed', () {
      const String source =
          'M -6.0 2.0 L 338.25 2.0 L 338.25 48.25 L -6.0 48.25 Z';
      expect(QuranPolygon.looksLikePath(source), isTrue);
      expect(QuranPolygon.parsePointList(source), isNull);
    });
  });
}
