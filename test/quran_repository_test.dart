import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/data/datasources/quran_data_source.dart';
import 'package:islamic_world/features/quran/data/models/quran_marker_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_surah_model.dart';
import 'package:islamic_world/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';
import 'package:islamic_world/features/quran/domain/quran_errors.dart';
import 'package:islamic_world/features/quran/domain/repositories/quran_repository.dart';

/// Configurable fake behind the repository under test. Records calls so tests
/// can assert the repository reads each requested file exactly once and never
/// scans anything.
class FakeQuranDataSource implements QuranDataSource {
  FakeQuranDataSource({this.layoutForPage, this.svgForPage});

  /// SVG returned per key; throw from a closure to simulate a missing file.
  final String Function(QuranPageKey key)? svgForPage;

  /// Layout returned per key.
  final QuranPageLayout Function(QuranPageKey key)? layoutForPage;

  final List<QuranPageKey> svgReads = <QuranPageKey>[];
  final List<QuranPageKey> layoutReads = <QuranPageKey>[];

  String _svg(QuranPageKey key) {
    return svgForPage == null ? '<svg/>' : svgForPage!(key);
  }

  QuranPageLayout _layout(QuranPageKey key) {
    if (layoutForPage != null) {
      return layoutForPage!(key);
    }
    return QuranPageLayout(key: key, ayahBoxes: const <QuranAyahBox>[]);
  }

  @override
  Future<String> readPageSvg(QuranPageKey key) async {
    svgReads.add(key);
    return _svg(key);
  }

  @override
  Future<QuranPageLayout> readPageLayout(QuranPageKey key) async {
    layoutReads.add(key);
    return _layout(key);
  }

  @override
  Future<List<QuranSurahMetadata>> readSurahMetadata(
    QuranRiwayah riwayah,
  ) async {
    return const <QuranSurahMetadata>[];
  }

  @override
  Future<List<QuranMarker>> readMarkers(QuranRiwayah riwayah) async {
    return const <QuranMarker>[];
  }
}

void main() {
  group('invalid input', () {
    test('page 0, 605, -1 and 999 throw InvalidPageNumberException', () async {
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: FakeQuranDataSource(),
      );
      for (final int page in <int>[0, 605, -1, 999]) {
        await expectLater(
          repository.getPage(QuranRiwayah.hafs, page),
          throwsA(isA<InvalidPageNumberException>()),
          reason: 'page $page',
        );
        await expectLater(
          repository.getPageSvg(QuranRiwayah.warsh, page),
          throwsA(isA<InvalidPageNumberException>()),
          reason: 'page $page',
        );
        await expectLater(
          repository.getPageLayout(QuranRiwayah.hafs, page),
          throwsA(isA<InvalidPageNumberException>()),
          reason: 'page $page',
        );
      }
    });

    test('unknown riwayah tokens throw, never silently pick a default', () {
      expect(
        () => quranRiwayahFromToken('madani'),
        throwsA(isA<QuranRiwayahException>()),
      );
    });
  });

  group('riwayah separation (no fallback, ever)', () {
    test('Hafs and Warsh reads hit different sources independently', () async {
      final FakeQuranDataSource source = FakeQuranDataSource(
        svgForPage: (QuranPageKey key) => '<svg ${key.riwayah.name}/>',
      );
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      final String hafsSvg = await repository.getPageSvg(
        QuranRiwayah.hafs,
        300,
      );
      final String warshSvg = await repository.getPageSvg(
        QuranRiwayah.warsh,
        300,
      );

      expect(hafsSvg, contains('hafs'));
      expect(warshSvg, contains('warsh'));
      expect(
        source.svgReads,
        contains(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 300),
        ),
      );
      expect(
        source.svgReads,
        contains(
          const QuranPageKey(riwayah: QuranRiwayah.warsh, pageNumber: 300),
        ),
      );
    });

    test('a missing Hafs page does not fall back to Warsh', () async {
      final FakeQuranDataSource source = FakeQuranDataSource(
        svgForPage: (QuranPageKey key) {
          if (key.riwayah == QuranRiwayah.hafs) {
            throw PageSvgMissingException(
              riwayah: key.riwayah,
              pageNumber: key.pageNumber,
              path: 'hafs/300.svg',
            );
          }
          return '<svg warsh/>';
        },
      );
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      await expectLater(
        repository.getPageSvg(QuranRiwayah.hafs, 300),
        throwsA(isA<PageSvgMissingException>()),
      );
      expect(
        source.svgReads,
        isNot(
          contains(
            const QuranPageKey(riwayah: QuranRiwayah.warsh, pageNumber: 300),
          ),
        ),
      );
    });
  });

  group('cache and preloading', () {
    test('repeated reads hit the source exactly once', () async {
      final FakeQuranDataSource source = FakeQuranDataSource();
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      await repository.getPage(QuranRiwayah.hafs, 300);
      await repository.getPage(QuranRiwayah.hafs, 300);
      await repository.getPageSvg(QuranRiwayah.hafs, 300);
      await repository.getPageLayout(QuranRiwayah.hafs, 300);

      expect(source.svgReads, hasLength(1));
      expect(source.layoutReads, hasLength(1));
      expect(
        repository.cachedKeys,
        contains(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 300),
        ),
      );
    });

    test('cache holds at most three pages with LRU eviction', () async {
      final FakeQuranDataSource source = FakeQuranDataSource();
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      await repository.getPage(QuranRiwayah.hafs, 1);
      await repository.getPage(QuranRiwayah.hafs, 2);
      await repository.getPage(QuranRiwayah.hafs, 3);
      await repository.getPage(QuranRiwayah.hafs, 4);

      expect(repository.cachedKeys, hasLength(3));
      expect(
        repository.cachedKeys,
        contains(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 4),
        ),
      );
    });

    test('preloadNeighbour loads page+1 only, and stops at 604', () async {
      final FakeQuranDataSource source = FakeQuranDataSource();
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      await repository.preloadNeighbour(
        const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 299),
      );
      expect(
        repository.cachedKeys,
        contains(
          const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 300),
        ),
      );

      final int readsBefore = source.svgReads.length;
      await repository.preloadNeighbour(
        const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 604),
      );
      expect(source.svgReads.length, readsBefore);
    });

    test('clearCache empties the page cache', () async {
      final FakeQuranDataSource source = FakeQuranDataSource();
      final QuranRepository repository = QuranRepositoryImpl(
        dataSource: source,
      );

      await repository.getPage(QuranRiwayah.hafs, 1);
      repository.clearCache();

      expect(repository.cachedKeys, isEmpty);
      await repository.getPage(QuranRiwayah.hafs, 1);
      expect(source.svgReads, hasLength(2));
    });
  });
}
