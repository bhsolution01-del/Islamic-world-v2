import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/features/quran/presentation/rendering/quran_svg_renderer.dart';
import 'package:islamic_world/features/quran/presentation/rendering/quran_svg_view_box.dart';

void main() {
  group('QuranSvgViewBox.tryParse — real KFQC viewBoxes', () {
    test('parses a negative-origin Hafs viewBox', () {
      final QuranSvgViewBox? vb = QuranSvgViewBox.tryParse(
        '<svg xmlns="http://www.w3.org/2000/svg" '
        'viewBox="-53.3109 -198.4777 345 550" xml:space="preserve">',
      );
      expect(vb, isNotNull);
      expect(vb!.minX, closeTo(-53.3109, 1e-9));
      expect(vb.minY, closeTo(-198.4777, 1e-9));
      expect(vb.width, 345);
      expect(vb.height, 550);
      expect(vb.aspectRatio, closeTo(345 / 550, 1e-12));
    });

    test('parses a zero-origin viewBox', () {
      final QuranSvgViewBox? vb =
          QuranSvgViewBox.tryParse('<svg viewBox="0 0 345 550">');
      expect(vb, isNotNull);
      expect(vb!.minX, 0);
      expect(vb.minY, 0);
      expect(vb.width, 345);
      expect(vb.height, 550);
    });

    test('parses the Warsh offset-origin viewBox', () {
      final QuranSvgViewBox? vb =
          QuranSvgViewBox.tryParse('<svg viewBox="-6 0 345 550">');
      expect(vb, isNotNull);
      expect(vb!.minX, -6);
      expect(vb.minY, 0);
    });

    test('the origin does not affect the aspect ratio', () {
      final QuranSvgViewBox zero =
          QuranSvgViewBox.tryParse('<svg viewBox="0 0 345 550">')!;
      final QuranSvgViewBox negative =
          QuranSvgViewBox.tryParse('<svg viewBox="-53.3109 -198.4777 345 550">')!;
      expect(negative.aspectRatio, closeTo(zero.aspectRatio, 1e-12));
    });

    test('accepts comma separators and single quotes', () {
      final QuranSvgViewBox? vb =
          QuranSvgViewBox.tryParse("<svg viewBox='0,0,345,550'>");
      expect(vb, isNotNull);
      expect(vb!.width, 345);
      expect(vb.height, 550);
    });

    test('is case-insensitive on the attribute name', () {
      final QuranSvgViewBox? vb =
          QuranSvgViewBox.tryParse('<svg VIEWBOX="0 0 345 550">');
      expect(vb, isNotNull);
    });

    test('returns null when malformed or missing', () {
      expect(QuranSvgViewBox.tryParse(''), isNull);
      expect(QuranSvgViewBox.tryParse('<svg></svg>'), isNull);
      expect(QuranSvgViewBox.tryParse('<svg viewBox="abc">'), isNull);
      expect(QuranSvgViewBox.tryParse('<svg viewBox="0 0 345">'), isNull);
      expect(QuranSvgViewBox.tryParse('<svg viewBox="0 0 0 0">'), isNull);
      expect(QuranSvgViewBox.tryParse('<svg viewBox="0 0 -345 550">'), isNull);
      expect(QuranSvgViewBox.tryParse('<svg viewBox="0 0 345 NaN">'), isNull);
    });

    test('only inspects the leading scan window', () {
      final String padded =
          '<svg' + ' ' * 8000 + 'viewBox="0 0 345 550">';
      expect(QuranSvgViewBox.tryParse(padded), isNull);
      expect(
        QuranSvgViewBox.tryParse(padded, limit: 16384),
        isNotNull,
      );
    });
  });

  group('QuranSvgRenderer.fitWithin — proportional layout', () {
    const QuranSvgViewBox page = QuranSvgViewBox(
      minX: 0,
      minY: 0,
      width: 345,
      height: 550,
    );

    test('fits to width when height allows', () {
      final Size fitted =
          QuranSvgRenderer.fitWithin(const Size(400, 1000), page);
      expect(fitted.width, closeTo(400, 1e-9));
      expect(fitted.height, closeTo(400 / (345 / 550), 1e-9));
    });

    test('fits to height when width allows', () {
      final Size fitted =
          QuranSvgRenderer.fitWithin(const Size(400, 300), page);
      expect(fitted.height, closeTo(300, 1e-9));
      expect(fitted.width, closeTo(300 * (345 / 550), 1e-9));
    });

    test('never stretches: output ratio always equals the viewBox ratio', () {
      for (final Size constraints in <Size>[
        const Size(100, 1000),
        const Size(900, 200),
        const Size(500, 500),
        const Size(10, 10),
      ]) {
        final Size fitted = QuranSvgRenderer.fitWithin(constraints, page);
        expect(
          fitted.width / fitted.height,
          closeTo(page.aspectRatio, 1e-9),
          reason: 'constraint $constraints must not distort the page',
        );
      }
    });

    test('unusable constraints fall back to the document natural size', () {
      final Size unbounded = QuranSvgRenderer.fitWithin(Size.infinite, page);
      expect(unbounded.width, 345);
      expect(unbounded.height, 550);
    });
  });
}
