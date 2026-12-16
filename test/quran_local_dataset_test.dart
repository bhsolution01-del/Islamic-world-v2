import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/data/datasources/local_quran_data_source.dart';
import 'package:islamic_world/features/quran/data/models/quran_marker_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_surah_model.dart';
import 'package:islamic_world/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';
import 'package:islamic_world/features/quran/domain/repositories/quran_repository.dart';

/// Locates the read-only `quran/` dataset root starting from [Directory.current]
/// (`flutter test` runs with the package directory as cwd) and walking up a
/// few levels. Never writes anything; throws only when the dataset is absent.
String resolveQuranRoot() {
  Directory dir = Directory.current;
  for (int i = 0; i < 4; i++) {
    final String candidate =
        '${dir.path}${Platform.pathSeparator}quran${Platform.pathSeparator}';
    final File probe = File(
      '${candidate}hafs-kfqc${Platform.pathSeparator}svg'
      '${Platform.pathSeparator}001.svg',
    );
    if (probe.existsSync()) {
      return candidate;
    }
    dir = dir.parent;
  }
  throw StateError(
    'Could not locate the quran/ dataset root from ${Directory.current.path}.',
  );
}

int countFiles(String path, String extension) {
  final Directory dir = Directory(path);
  if (!dir.existsSync()) {
    return -1;
  }
  return dir
      .listSync()
      .whereType<File>()
      .where((File f) => f.path.endsWith(extension))
      .length;
}

void main() {
  late final String root;
  late final LocalQuranDataSource hafsSource;
  late final QuranRepository repository;

  setUpAll(() {
    root = resolveQuranRoot();
    hafsSource = LocalQuranDataSource(quranRootPath: root);
    repository = QuranRepositoryImpl(
      dataSource: LocalQuranDataSource(quranRootPath: root),
    );
  });

  group('dataset integrity (read-only)', () {
    test('Hafs ships 604 SVGs and 604 page JSONs plus index files', () {
      expect(countFiles('${root}hafs-kfqc/svg', '.svg'), 604);
      expect(countFiles('${root}hafs-kfqc/json', '.json'), 606);
      expect(File('${root}hafs-kfqc/json/markers.json').existsSync(), isTrue);
      expect(File('${root}hafs-kfqc/json/surah.json').existsSync(), isTrue);
    });

    test('Warsh ships 604 SVGs and 604 page JSONs plus index files', () {
      expect(countFiles('${root}warsh-kfqc/svg', '.svg'), 604);
      expect(countFiles('${root}warsh-kfqc/json', '.json'), 606);
      expect(File('${root}warsh-kfqc/json/markers.json').existsSync(), isTrue);
      expect(File('${root}warsh-kfqc/json/surah.json').existsSync(), isTrue);
    });

    test('spot files 001, 300 and 604 exist for both transmissions', () {
      for (final QuranRiwayah riwayah in QuranRiwayah.values) {
        for (final int page in <int>[1, 300, 604]) {
          final String stem = page.toString().padLeft(3, '0');
          expect(
            File('$root${riwayah.rootDirectoryName}/svg/$stem.svg')
                .existsSync(),
            isTrue,
            reason: '${riwayah.displayName} svg $stem',
          );
          expect(
            File('$root${riwayah.rootDirectoryName}/json/$stem.json')
                .existsSync(),
            isTrue,
            reason: '${riwayah.displayName} json $stem',
          );
        }
      }
    });
  });

  group('surah metadata', () {
    test('decodes 114 entries with Al-Fatiha first', () async {
      final List<QuranSurahMetadata> list =
          await repository.getSurahMetadata(QuranRiwayah.hafs);
      expect(list, hasLength(114));
      expect(list.first.number, 1);
      expect(list.first.nameArabic, 'الفاتحة');
      expect(list.first.nameEnglish, 'Al-Fatiha');
      expect(list.first.ayahCount, 7);
      expect(list.first.startPageNumber, 1);
      expect(list[1].number, 2);
      expect(list[1].ayahCount, 286);
    });
  });

  group('markers', () {
    test('decode with values preserved from page 1', () async {
      final List<QuranMarker> markers =
          await repository.getMarkers(QuranRiwayah.hafs);
      expect(markers, isNotEmpty);
      expect(markers.first.pageNumber, 1);
      expect(markers.first.ayahNumber, 1);
      expect(markers.first.x, closeTo(66.48, 1e-9));
      expect(markers.first.y, closeTo(34.46, 1e-9));
    });
  });
}
