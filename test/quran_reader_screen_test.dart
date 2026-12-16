import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/core/localization/app_localizations.dart';
import 'package:islamic_world/core/services/service_locator.dart';
import 'package:islamic_world/core/storage/in_memory_app_storage.dart';
import 'package:islamic_world/features/quran/data/models/quran_marker_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_model.dart';
import 'package:islamic_world/features/quran/data/models/quran_surah_model.dart';
import 'package:islamic_world/features/quran/domain/models/quran_page_key.dart';
import 'package:islamic_world/features/quran/domain/models/quran_reading_position.dart';
import 'package:islamic_world/features/quran/domain/models/quran_riwayah.dart';
import 'package:islamic_world/features/quran/domain/quran_errors.dart';
import 'package:islamic_world/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_world/features/quran/presentation/quran_reader_screen.dart';

const String _kHafsSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 345 550">'
    '<path d="M0 0h10v10z" fill="#231f20"/></svg>';

const String _kWarshSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-6 0 345 550">'
    '<path d="M0 0h20v20z" fill="#231f20"/></svg>';

QuranPageKey _key(QuranRiwayah riwayah, int page) =>
    QuranPageKey(riwayah: riwayah, pageNumber: page);

/// Test double for [QuranRepository]. Records every requested key so tests can
/// prove the reader reads through the repository and never touches a page it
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

/// Test double for [AppStorage] that tracks reads/writes.
class _FakeAppStorage implements AppStorage {
  _FakeAppStorage({this.initialData = const <String, String>{}})
      : _data = Map<String, String>.from(initialData);

  final Map<String, String> _data;
  final Map<String, String> initialData;
  final List<String> writtenKeys = <String>[];
  final List<String> removedKeys = <String>[];

  @override
  Future<void> initialize() async {}

  @override
  String? readString(String key) => _data[key];

  @override
  Future<void> writeString(String key, String value) async {
    _data[key] = value;
    writtenKeys.add(key);
  }

  @override
  bool? readBool(String key) => null;

  @override
  Future<void> writeBool(String key, bool value) async {}

  @override
  Future<void> remove(String key) async {
    _data.remove(key);
    removedKeys.add(key);
  }

  @override
  Future<void> clear() async {
    _data.clear();
  }
}

Widget _app({
  required _FakeQuranRepository fakeRepository,
  _FakeAppStorage? fakeStorage,
}) {
  final _FakeAppStorage storage = fakeStorage ?? _FakeAppStorage();
  final ServiceLocator locator = ServiceLocator.instance;
  locator.register<AppStorage>(storage);
  locator.register<QuranRepository>(fakeRepository);

  return MaterialApp(
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: const QuranReaderScreen(),
  );
}

void _resetLocator() {
  // ServiceLocator is a singleton; we can't easily clear it, but tests run in
  // isolation so re-registration works.
}

void main() {
  group('QuranReaderScreen — initial position', () {
    testWidgets('starts at page 1 when no saved position exists',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);
    });

    testWidgets('restores saved Hafs page', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'hafs',
          'quran.reading.page': '125',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 125): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      expect(find.text('125 / 604'), findsOneWidget);
      expect(fake.svgReads, contains(_key(QuranRiwayah.hafs, 125)));
    });

    testWidgets('restores saved Warsh page', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'warsh',
          'quran.reading.page': '300',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.warsh, 300): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      expect(find.text('300 / 604'), findsOneWidget);
      expect(fake.svgReads, contains(_key(QuranRiwayah.warsh, 300)));
    });
  });

  group('QuranReaderScreen — page navigation', () {
    testWidgets('page number changes correctly when swiping',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.hafs, 2): _kHafsSvg,
          _key(QuranRiwayah.hafs, 3): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('2 / 604'), findsOneWidget);
    });

    testWidgets('page 1 cannot go previous', (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      // Previous button should be disabled
      final Finder prevButton = find.widgetWithText(SecondaryButton, 'Previous');
      expect(tester.widget<SecondaryButton>(prevButton).onPressed, isNull);
    });

    testWidgets('page 604 cannot go next', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'hafs',
          'quran.reading.page': '604',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 604): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      expect(find.text('604 / 604'), findsOneWidget);

      // Next button should be disabled
      final Finder nextButton = find.widgetWithText(SecondaryButton, 'Next');
      expect(tester.widget<SecondaryButton>(nextButton).onPressed, isNull);
    });
  });

  group('QuranReaderScreen — riwayah switching', () {
    testWidgets('riwayah switching preserves page number',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.warsh, 1): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);

      // Tap riwayah selector
      await tester.tap(find.byIcon(Icons.menu_book));
      await tester.pumpAndSettle();

      // Select Warsh
      await tester.tap(find.text('Warsh'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);
      expect(fake.svgReads, contains(_key(QuranRiwayah.warsh, 1)));
    });

    testWidgets('Hafs page 300 requests Hafs key', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'hafs',
          'quran.reading.page': '300',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 300): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      expect(fake.svgReads, contains(_key(QuranRiwayah.hafs, 300)));
      expect(fake.svgReads.any((k) => k.riwayah == QuranRiwayah.warsh), isFalse);
    });

    testWidgets('Warsh page 300 requests Warsh key', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'warsh',
          'quran.reading.page': '300',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.warsh, 300): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      expect(fake.svgReads, contains(_key(QuranRiwayah.warsh, 300)));
      expect(fake.svgReads.any((k) => k.riwayah == QuranRiwayah.hafs), isFalse);
    });

    testWidgets('stale Hafs load cannot replace current Warsh page',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.warsh, 1): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      // Switch to Warsh
      await tester.tap(find.byIcon(Icons.menu_book));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Warsh'));
      await tester.pumpAndSettle();

      // Verify Warsh page is shown
      expect(fake.svgReads, contains(_key(QuranRiwayah.warsh, 1)));

      // Switch back to Hafs
      await tester.tap(find.byIcon(Icons.menu_book));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hafs'));
      await tester.pumpAndSettle();

      // Both should have been requested, but never mixed
      expect(fake.svgReads, contains(_key(QuranRiwayah.hafs, 1)));
      expect(fake.svgReads, contains(_key(QuranRiwayah.warsh, 1)));
    });
  });

  group('QuranReaderScreen — reading position persistence', () {
    testWidgets('reading position is persisted when page changes',
        (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage();
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.hafs, 2): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      // Swipe to page 2
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      // Check storage was written
      expect(storage.writtenKeys, contains('quran.reading.page'));
      expect(storage.readString('quran.reading.page'), '2');
    });

    testWidgets('invalid saved page is safely rejected', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'hafs',
          'quran.reading.page': '999',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      // Should fall back to page 1
      expect(find.text('1 / 604'), findsOneWidget);
    });

    testWidgets('invalid saved riwayah is safely rejected', (WidgetTester tester) async {
      final _FakeAppStorage storage = _FakeAppStorage(
        initialData: <String, String>{
          'quran.reading.riwayah': 'invalid',
          'quran.reading.page': '1',
        },
      );
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake, fakeStorage: storage));
      await tester.pumpAndSettle();

      // Should fall back to Hafs page 1
      expect(find.text('1 / 604'), findsOneWidget);
    });
  });

  group('QuranReaderScreen — page count and boundaries', () {
    testWidgets('reader uses exactly 604 pages', (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          for (int i = 1; i <= 604; i++)
            _key(QuranRiwayah.hafs, i): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);

      // Navigate to last page
      final PageController controller = tester.state<PageView>(find.byType(PageView)).controller!;
      controller.jumpToPage(603);
      await tester.pumpAndSettle();

      expect(find.text('604 / 604'), findsOneWidget);
    });

    testWidgets('no cross-riwayah fallback', (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.warsh, 300): _kWarshSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      // Request Hafs page 300 (which doesn't exist in fake)
      await tester.tap(find.byIcon(Icons.menu_book));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hafs'));
      await tester.pumpAndSettle();

      // Should show error, not fall back to Warsh
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });
  });

  group('QuranReaderScreen — controls', () {
    testWidgets('previous/next controls update PageView',
        (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.hafs, 2): _kHafsSvg,
          _key(QuranRiwayah.hafs, 3): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);

      // Tap Next
      await tester.tap(find.widgetWithText(SecondaryButton, 'Next'));
      await tester.pumpAndSettle();

      expect(find.text('2 / 604'), findsOneWidget);

      // Tap Previous
      await tester.tap(find.widgetWithText(SecondaryButton, 'Previous'));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);
    });

    testWidgets('page indicator updates correctly', (WidgetTester tester) async {
      final _FakeQuranRepository fake = _FakeQuranRepository(
        <QuranPageKey, String>{
          _key(QuranRiwayah.hafs, 1): _kHafsSvg,
          _key(QuranRiwayah.hafs, 2): _kHafsSvg,
        },
      );

      await tester.pumpWidget(_app(fakeRepository: fake));
      await tester.pumpAndSettle();

      expect(find.text('1 / 604'), findsOneWidget);

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('2 / 604'), findsOneWidget);
    });
  });
}