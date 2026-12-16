import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/core/localization/app_localizations.dart';
import 'package:islamic_world/core/services/service_locator.dart';
import 'package:islamic_world/core/widgets/error_state.dart';
import 'package:islamic_world/core/widgets/loading_state.dart';
import 'package:islamic_world/features/quran/data/models/quran_marker_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_surah_model.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';
import 'package:islamic_world/features/quran/domain/quran_errors.dart';
import 'package:islamic_world/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_world/features/quran/presentation/rendering/quran_svg_renderer.dart';
import 'package:islamic_world/features/quran/presentation/widgets/quran_svg_page.dart';

const String _kHafsSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 345 550">'
    '<path d="M0 0h10v10z" fill="#231f20"/></svg>';

const String _kWarshSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 0 345 550">'
    '<path d="M0 0h20v20z" fill="#231f20"/></svg>';

const String _kNoViewBoxSvg =
    '<svg xmlns="http://www.w3.org/2000/svg"><path d="M0 0h10v10z"/></svg>';

QuranPageKey _key(QuranRiwayah riwayah, int page) =>
    QuranPageKey(riwayah: riwayah, pageNumber: page);

/// Test double for [QuranRepository]. Records every requested key so tests can
/// prove the widget reads through the repository and never touches a page it
/// was not asked for.
class _FakeQuranRepository implements QuranRepository {
  _FakeQuranRepository(this.pages);

  final Map<QuranPageKey, String> pages;
  final List<QuranPageKey> svgReads = <QuranPageKey>[];

  @override
  Future<String> getPageSvg(QuranRiwayah riwayah, int pageNumber) async {
    final QuranPageKey key = _key(riwayah, pageNumber);
    svgReads.add(key);
    final String? svg = pages[key];
    if (svg == null) {
      throw PageSvgMissingException(
        riwayah: riwayah,
        pageNumber: pageNumber,
        path: 'fake/${key.fileStem}.svg',
      );
    }
    return svg;
  }

  @override
  Future<QuranPage> getPage(QuranRiwayah riwayah, int pageNumber) async {
    final QuranPageKey key = _key(riwayah, pageNumber);
    final String svg = await getPageSvg(riwayah, pageNumber);
    return QuranPage(
      key: key,
      svgContent: svg,
      layout: QuranPageLayout(key: key, ayahBoxes: const <QuranAyahBox>[]),
    );
  }

  @override
  Future<QuranPageLayout> getPageLayout(
    QuranRiwayah riwayah,
    int pageNumber,
  ) async {
    final QuranPageKey key = _key(riwayah, pageNumber);
    return QuranPageLayout(key: key, ayahBoxes: const <QuranAyahBox>[]);
  }

  @override
  Future<List<QuranSurahMetadata>> getSurahMetadata(
    QuranRiwayah riwayah,
  ) async {
    return const <QuranSurahMetadata>[];
  }

  @override
  Future<List<QuranMarker>> getMarkers(QuranRiwayah riwayah) async {
    return const <QuranMarker>[];
  }

  @override
  Future<void> preloadPage(QuranRiwayah riwayah, int pageNumber) =>
      getPageSvg(riwayah, pageNumber).then<void>((String _) {});

  @override
  Future<void> preloadNeighbour(QuranPageKey key) async {
    await preloadPage(key.riwayah, key.pageNumber + 1);
  }

  @override
  void clearCache() {}

  @override
  List<QuranPageKey> get cachedKeys => <QuranPageKey>[];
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
        child: SizedBox(
          width: 200,
          height: 300,
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('QuranSvgPage — loading then rendering', () {
    testWidgets('shows loading first, then renders (no artificial delay)',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{_key(QuranRiwayah.hafs, 1): _kHafsSvg},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 1,
        repository: fake,
      )));

      // First frame: the page is still being read.
      expect(find.byType(LoadingState), findsOneWidget);
      expect(find.byType(QuranSvgRenderer), findsNothing);

      await tester.pumpAndSettle();

      expect(find.byType(QuranSvgRenderer), findsOneWidget);
      expect(find.byType(LoadingState), findsNothing);
      expect(find.byType(ErrorState), findsNothing);
    });

    testWidgets(
        'renders Hafs page 1 through the repository (no hard-coded paths)',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{_key(QuranRiwayah.hafs, 1): _kHafsSvg},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 1,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(QuranSvgRenderer), findsOneWidget);
      expect(fake.svgReads, <QuranPageKey>[_key(QuranRiwayah.hafs, 1)]);
      expect(_renderedSource(tester), _kHafsSvg);
    });

    testWidgets('renders Warsh page 1 through the repository',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{_key(QuranRiwayah.warsh, 1): _kWarshSvg},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.warsh,
        pageNumber: 1,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(QuranSvgRenderer), findsOneWidget);
      expect(fake.svgReads, <QuranPageKey>[_key(QuranRiwayah.warsh, 1)]);
      expect(_renderedSource(tester), _kWarshSvg);
    });
  });

  group('QuranSvgPage — validation', () {
    testWidgets('rejects page 0 without reaching the repository',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 0,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(fake.svgReads, isEmpty);
    });

    testWidgets('rejects page 605 without reaching the repository',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 605,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(fake.svgReads, isEmpty);
    });

    testWidgets('an SVG without a viewBox fails with a readable error',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{_key(QuranRiwayah.hafs, 2): _kNoViewBoxSvg},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 2,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.textContaining('viewBox'), findsOneWidget);
      expect(find.byType(QuranSvgRenderer), findsNothing);
    });
  });

  group('QuranSvgPage — Hafs/Warsh isolation', () {
    testWidgets('switching riwayah reloads and never reuses the other page',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.warsh, 1): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 1,
        repository: fake,
      )));
      await tester.pumpAndSettle();
      expect(_renderedSource(tester), _kHafsSvg);

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.warsh,
        pageNumber: 1,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(_renderedSource(tester), _kWarshSvg);
      expect(fake.svgReads, <QuranPageKey>[
        _key(QuranRiwayah.hafs, 1),
        _key(QuranRiwayah.warsh, 1),
      ]);
    });

    testWidgets('a missing Hafs page never falls back to Warsh',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{_key(QuranRiwayah.warsh, 300): _kWarshSvg},
      );

      await tester.pumpWidget(_app(QuranSvgPage(
        riwayah: QuranRiwayah.hafs,
        pageNumber: 300,
        repository: fake,
      )));
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.byType(QuranSvgRenderer), findsNothing);
      // Only the requested transmission was ever touched.
      expect(fake.svgReads, <QuranPageKey>[_key(QuranRiwayah.hafs, 300)]);
      expect(
        fake.svgReads.contains(_key(QuranRiwayah.warsh, 300)),
        isFalse,
      );
    });
  });

  group('QuranSvgPage — repository resolution', () {
    testWidgets('reports an explicit error when no repository is available',
        (WidgetTester tester) async {
      expect(
        ServiceLocator.instance.isRegistered<QuranRepository>(),
        isFalse,
        reason: 'this test file must not bootstrap the app services',
      );

      await tester.pumpWidget(
        _app(const QuranSvgPage(
          riwayah: QuranRiwayah.hafs,
          pageNumber: 1,
        )),
      );
      await tester.pumpAndSettle();

      expect(find.byType(ErrorState), findsOneWidget);
      expect(find.textContaining('QuranRepository'), findsOneWidget);
      expect(find.byType(QuranSvgRenderer), findsNothing);
    });
  });
}

/// The SVG string currently handed to the renderer, if it is on screen.
String? _renderedSource(WidgetTester tester) {
  final Finder finder = find.byType(QuranSvgRenderer);
  if (finder.evaluate().isEmpty) {
    return null;
  }
  return tester.widget<QuranSvgRenderer>(finder).svgSource;
}
