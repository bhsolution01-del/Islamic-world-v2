import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/data/mappers/quran_json_mappers.dart';
import 'package:islamic_world/features/quran/data/models/quran_page_json_model.dart';
import 'package:islamic_world/features/quran/domain/quran_errors.dart';

void main() {
  group('page JSON decoding', () {
    test('decodes Hafs ayah boxes with verbatim polygons', () {
      final List<dynamic> json = <dynamic>[
        <String, dynamic>{
          'ayahNumber': 1,
          'surahNumber': 1,
          'x': 66.48,
          'y': 34.46,
          'polygon': '181.08,18.31 57.54,18.31 57.54,48.94 181.08,48.94',
        },
      ];
      final List<QuranAyahBox> boxes =
          decodeAyahBoxList(json, pathForErrors: 'test');
      expect(boxes, hasLength(1));
      expect(boxes.first.ayahNumber, 1);
      expect(boxes.first.surahNumber, 1);
      expect(boxes.first.x, closeTo(66.48, 1e-9));
      expect(boxes.first.isPathPolygon, isFalse);
      expect(boxes.first.polygonPoints, hasLength(4));
    });

    test('keeps repeated ayahs without merging', () {
      final List<dynamic> json = <dynamic>[
        <String, dynamic>{
          'ayahNumber': 44,
          'surahNumber': 4,
          'x': 1.0,
          'y': 2.0,
          'polygon': 'M 0.0 0.0 L 1.0 0.0 Z',
        },
        <String, dynamic>{
          'ayahNumber': 44,
          'surahNumber': 4,
          'x': 3.0,
          'y': 4.0,
          'polygon': 'M 5.0 5.0 L 6.0 5.0 Z',
        },
      ];
      final List<QuranAyahBox> boxes =
          decodeAyahBoxList(json, pathForErrors: 'test');
      expect(boxes, hasLength(2));
      expect(boxes[1].isPathPolygon, isTrue);
    });

    test('invalid JSON structure throws MalformedQuranDataException', () {
      expect(
        () => decodeAyahBoxList(
          <String, dynamic>{'not': 'a list'},
          pathForErrors: 'test',
        ),
        throwsA(isA<MalformedQuranDataException>()),
      );
      expect(
        () => decodeAyahBoxList(
          <dynamic>['not a map'],
          pathForErrors: 'test',
        ),
        throwsA(isA<MalformedQuranDataException>()),
      );
      expect(
        () => decodeAyahBoxList(
          <dynamic>[
            <String, dynamic>{'ayahNumber': 'one'},
          ],
          pathForErrors: 'test',
        ),
        throwsA(isA<MalformedQuranDataException>()),
      );
    });
  });
}
