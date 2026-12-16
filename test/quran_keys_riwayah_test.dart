import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/data/cache/quran_page_lru_cache.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';

QuranPage _page(QuranRiwayah riwayah, int pageNumber, [String svg = 'svg']) {
  final QuranPageKey key = QuranPageKey(riwayah: riwayah, pageNumber: pageNumber);
  return QuranPage(
    key: key,
    svgContent: svg,
    layout: QuranPageLayout(key: key, ayahBoxes: const <QuranAyahBox>[]),
  );
}

void main() {
  group('QuranPageKey', () {
    test('equal keys hash and compare equally', () {
      const QuranPageKey a = QuranPageKey(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 1,
      );
      const QuranPageKey b = QuranPageKey(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 1,
      );
      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
    });

    test('Hafs page 1 differs from Warsh page 1', () {
      const QuranPageKey hafs =
          QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 1);
      const QuranPageKey warsh =
          QuranPageKey(riwayah: QuranRiwayah.warsh, pageNumber: 1);
      expect(hafs == warsh, isFalse);
      expect(hafs.hashCode == warsh.hashCode, isFalse);
    });

    test('zero-padded file stems', () {
      expect(
        const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 1).fileStem,
        '001',
      );
      expect(
        const QuranPageKey(riwayah: QuranRiwayah.warsh, pageNumber: 300)
            .fileStem,
        '300',
      );
      expect(
        const QuranPageKey(riwayah: QuranRiwayah.hafs, pageNumber: 604)
            .fileStem,
        '604',
      );
    });

    test('page numbers are bounded by the dataset range', () {
      expect(QuranPageNumbers.isValid(1), isTrue);
      expect(QuranPageNumbers.isValid(604), isTrue);
      expect(QuranPageNumbers.isValid(0), isFalse);
      expect(QuranPageNumbers.isValid(605), isFalse);
      expect(QuranPageNumbers.isValid(-1), isFalse);
      expect(QuranPageNumbers.isValid(999), isFalse);
    });
  });

  group('QuranRiwayah', () {
    test('maps to the canonical on-disk directory names', () {
      expect(QuranRiwayah.hafs.rootDirectoryName, 'hafs-kfqc');
      expect(QuranRiwayah.warsh.rootDirectoryName, 'warsh-kfqc');
    });

    test('parses flexible tokens without guessing across transmissions', () {
      expect(quranRiwayahFromToken('hafs'), QuranRiwayah.hafs);
      expect(quranRiwayahFromToken('hafs-kfqc'), QuranRiwayah.hafs);
      expect(quranRiwayahFromToken('warsh'), QuranRiwayah.warsh);
      expect(quranRiwayahFromToken('warsh-kfqc'), QuranRiwayah.warsh);
      expect(
        () => quranRiwayahFromToken('qalun'),
        throwsA(isA<QuranRiwayahException>()),
      );
    });
  });
}
