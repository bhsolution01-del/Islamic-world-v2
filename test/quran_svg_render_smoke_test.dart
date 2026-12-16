import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:islamic_world/core/localization/app_localizations.dart';
import 'package:islamic_world/core/widgets/error_state.dart';
import 'package:islamic_world/features/quran/data/datasources/local_quran_data_source.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';
import 'package:islamic_world/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_world/features/quran/presentation/rendering/quran_svg_view_box.dart';
import 'package:islamic_world/features/quran/presentation/widgets/quran_svg_page.dart';

const List<int> _kSamplePages = <int>[1, 300, 604];

/// Finds the read-only `quran/` dataset by walking up from the package root.
/// Private to this file so Part 2A's own test helpers stay untouched.
String _resolveQuranRoot() {
  Directory dir = Directory.current;
  for (int depth = 0; depth < 4; depth++) {
    final String candidate = '${dir.path}/quran/';
    if (File('${candidate}hafs-kfqc/svg/001.svg').existsSync()) {
      return candidate;
    }
    final Directory parent = dir.parent;
    if (parent.path == dir.path) {
      break;
    }
    dir = parent;
  }
  throw StateError('quran/ dataset not found from ${Directory.current.path}.');
}

Widget _app(Widget child) {
  return MaterialApp(
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 240, height: 420, child: child),
      ),
    ),
  );
}

void main() {
  late final QuranRepository repository;

  setUpAll(() {
    repository = QuranRepositoryImpl(
      dataSource: LocalQuranDataSource(quranRootPath: _resolveQuranRoot()),
    );
  });

  group('KFQC pages load through the Part 2A repository', () {
    for (final QuranRiwayah riwayah in QuranRiwayah.values) {
      for (final int page in _kSamplePages) {
        test('${riwayah.displayName} page $page loads with a usable viewBox',
            () async {
          final QuranPage loaded = await repository.getPage(riwayah, page);

          expect(loaded.svgContent, contains('<svg'));
          expect(loaded.key.riwayah, riwayah);
          expect(loaded.key.pageNumber, page);

          final QuranSvgViewBox? viewBox =
              QuranSvgViewBox.tryParse(loaded.svgContent);
          expect(viewBox, isNotNull, reason: 'viewBox must be readable');
          expect(viewBox!.width, 345);
          expect(viewBox.height, 550);
          expect(viewBox.aspectRatio, closeTo(345 / 550, 1e-12));

          expect(loaded.layout.key, loaded.key);
        });
      }
    }
  });

  group('negative and offset viewBoxes are preserved', () {
    test('Hafs page 1 starts at a negative origin', () async {
      final QuranSvgViewBox vb = QuranSvgViewBox.tryParse(
        await repository.getPageSvg(QuranRiwayah.hafs, 1),
      )!;
      expect(vb.minX, lessThan(0));
      expect(vb.minY, lessThan(0));
    });

    test('Hafs pages 300 and 604 start at zero', () async {
      for (final int page in <int>[300, 604]) {
        final QuranSvgViewBox vb = QuranSvgViewBox.tryParse(
          await repository.getPageSvg(QuranRiwayah.hafs, page),
        )!;
        expect(vb.minX, 0, reason: 'page $page');
        expect(vb.minY, 0, reason: 'page $page');
      }
    });

    test('Warsh page 300 keeps its -6 horizontal offset', () async {
      final QuranSvgViewBox vb = QuranSvgViewBox.tryParse(
        await repository.getPageSvg(QuranRiwayah.warsh, 300),
      )!;
      expect(vb.minX, -6);
    });
  });

  group('riwayah isolation at the file level', () {
    test('Hafs and Warsh page 300 are genuinely different documents',
        () async {
      final String hafs = await repository.getPageSvg(QuranRiwayah.hafs, 300);
      final String warsh = await repository.getPageSvg(QuranRiwayah.warsh, 300);
      expect(hafs, isNot(warsh));
    });

    test('the requested key always matches the returned page', () async {
      final QuranSvgViewBox hafs = QuranSvgViewBox.tryParse(
        await repository.getPageSvg(QuranRiwayah.hafs, 604),
      )!;
      final QuranSvgViewBox warsh = QuranSvgViewBox.tryParse(
        await repository.getPageSvg(QuranRiwayah.warsh, 604),
      )!;
      // Warsh's final page keeps the -6 offset Hafs does not.
      expect(hafs.minX, 0);
      expect(warsh.minX, -6);
      expect(QuranPageNumbers.isValid(604), isTrue);
    });
  });

  group('page 1 layout carries the Al-Fatiha ayah boxes', () {
    test('Hafs page 1 records all seven ayahs', () async {
      final QuranPage loaded =
          await repository.getPage(QuranRiwayah.hafs, 1);
      expect(loaded.layout.ayahBoxes, hasLength(7));
      expect(loaded.layout.ayahBoxes.first.ayahNumber, 1);
      expect(loaded.layout.ayahBoxes.first.polygonSource, isNotEmpty);
    });
  });

  group('flutter_svg accepts the real KFQC document', () {
    Future<void> renderPage(
      WidgetTester tester,
      QuranRiwayah riwayah,
      int page,
    ) async {
      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: riwayah,
        pageNumber: page,
        repository: repository,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsNothing);
      expect(find.byType(SvgPicture), findsOneWidget);
    }

    testWidgets('renders Hafs page 001', (WidgetTester tester) async {
      await renderPage(tester, QuranRiwayah.hafs, 1);
    });

    testWidgets('renders Warsh page 001', (WidgetTester tester) async {
      await renderPage(tester, QuranRiwayah.warsh, 1);
    });

    testWidgets('renders Hafs page 604', (WidgetTester tester) async {
      await renderPage(tester, QuranRiwayah.hafs, 604);
    });
  });
}
