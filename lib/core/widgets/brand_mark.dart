import 'package:flutter/material.dart';

import '../constants/app_palette.dart';

/// The Islamic World brand mark.
///
/// A deliberately minimal geometric form: a softly pointed mihrab arch drawn as
/// a hairline gold gradient stroke. No crescent, no star, no mosque imagery -
/// just an abstract, elegant architectural silhouette.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 72,
    this.color,
    this.strokeWidth = 1.8,
  });

  /// Width and height of the mark.
  final double size;

  /// Optional single colour. When null a subtle gold gradient is used.
  final Color? color;

  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette =
        Theme.of(context).extension<AppPalette>() ?? AppPalette.light;
    final Color stroke = color ?? palette.secondary;
    final Color accent = color ?? palette.accent;

    return Semantics(
      label: 'Islamic World',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: _ArchMarkPainter(
            stroke: stroke,
            accent: accent,
            strokeWidth: strokeWidth,
          ),
        ),
      ),
    );
  }
}

class _ArchMarkPainter extends CustomPainter {
  const _ArchMarkPainter({
    required this.stroke,
    required this.accent,
    required this.strokeWidth,
  });

  final Color stroke;
  final Color accent;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect bounds = Offset.zero & size;
    final Rect inset = bounds.deflate(strokeWidth);
    final Shader shader = LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: <Color>[stroke, accent],
    ).createShader(bounds);

    final Paint paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(_archPath(inset), paint);

    final Paint innerPaint = Paint()
      ..color = stroke.withAlpha(90)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * 0.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(_archPath(inset.deflate(inset.width * 0.18)), innerPaint);
  }

  Path _archPath(Rect rect) {
    final double left = rect.left;
    final double right = rect.right;
    final double top = rect.top;
    final double bottom = rect.bottom;
    final double shoulder = top + rect.height * 0.34;
    final double apex = top;

    return Path()
      ..moveTo(left, bottom)
      ..lineTo(left, shoulder)
      ..quadraticBezierTo(left, apex, rect.center.dx, apex)
      ..quadraticBezierTo(right, apex, right, shoulder)
      ..lineTo(right, bottom);
  }

  @override
  bool shouldRepaint(_ArchMarkPainter oldDelegate) {
    return oldDelegate.stroke != stroke ||
        oldDelegate.accent != accent ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
