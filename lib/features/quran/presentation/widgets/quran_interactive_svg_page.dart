import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../data/models/quran_page_json_model.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/services/service_locator.dart';
import '../../domain/models/quran_ayah_reference.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_riwayah.dart';
import '../../domain/quran_errors.dart';
import '../../domain/repositories/quran_repository.dart';
import '../rendering/quran_render_config.dart';
import '../rendering/quran_svg_renderer.dart';
import '../rendering/quran_svg_view_box.dart';

/// A tap-aware Quran SVG page that supports ayah selection.
///
/// Wraps [QuranSvgRenderer] with a [GestureDetector] that maps tap coordinates
/// to ayah polygons from the page JSON layout. When an ayah is tapped, it
/// calls [onAyahTap] with the corresponding [QuranAyahReference].
class QuranInteractiveSvgPage extends StatefulWidget {
  const QuranInteractiveSvgPage({
    super.key,
    required this.riwayah,
    required this.pageNumber,
    required this.ayahBoxes,
    this.config = const QuranRenderConfig(),
    this.selectedAyah,
    this.onAyahTap,
    this.onAyahDoubleTap,
    this.repository,
  });

  final QuranRiwayah riwayah;
  final int pageNumber;
  final List<QuranAyahBox> ayahBoxes;
  final QuranRenderConfig config;
  final QuranAyahReference? selectedAyah;
  final ValueChanged<QuranAyahReference>? onAyahTap;
  final ValueChanged<QuranAyahReference>? onAyahDoubleTap;
  final QuranRepository? repository;

  @override
  State<QuranInteractiveSvgPage> createState() => _QuranInteractiveSvgPageState();
}

class _QuranInteractiveSvgPageState extends State<QuranInteractiveSvgPage> {
  String? _svgSource;
  QuranSvgViewBox? _viewBox;
  bool _loading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant QuranInteractiveSvgPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.riwayah != widget.riwayah ||
        oldWidget.pageNumber != widget.pageNumber ||
        !identical(oldWidget.repository, widget.repository)) {
      _loading = true;
      _svgSource = null;
      _viewBox = null;
      _error = null;
      _load();
    }
  }

  Future<void> _load() async {
    try {
      final QuranRepository? repository = widget.repository ??
          (ServiceLocator.instance.isRegistered<QuranRepository>()
              ? ServiceLocator.instance.get<QuranRepository>()
              : null);

      if (repository == null) {
        throw UnsupportedQuranSourceException(
          'QuranInteractiveSvgPage has no QuranRepository',
        );
      }

      final String svg = await repository.getPageSvg(widget.riwayah, widget.pageNumber);
      final QuranSvgViewBox? parsed = QuranSvgViewBox.tryParse(svg);

      if (!mounted) return;
      if (parsed == null) {
        throw MalformedQuranDataException(
          what: 'page SVG viewBox',
          path: '${widget.riwayah.rootDirectoryName}/svg/'
              '${widget.pageNumber.toString().padLeft(3, '0')}.svg',
          cause: 'the root <svg> element has no usable viewBox attribute',
        );
      }

      setState(() {
        _svgSource = svg;
        _viewBox = parsed;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2.4),
      );
    }

    if (_error != null) {
      return Center(
        child: Text(
          'Error: ${_error.toString()}',
          style: TextStyle(color: context.palette.error),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (_svgSource == null || _viewBox == null) {
      return const Center(child: Text('Failed to load page'));
    }

    final Size pageSize = QuranSvgRenderer.fitWithin(
      Size.infinite,
      _viewBox!,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final Size displaySize = QuranSvgRenderer.fitWithin(
          Size(constraints.maxWidth, constraints.maxHeight),
          _viewBox!,
        );

        final double scaleX = displaySize.width / pageSize.width;
        final double scaleY = displaySize.height / pageSize.height;

        return GestureDetector(
          onTapDown: (details) => _handleTap(details, scaleX, scaleY, context),
          onDoubleTapDown: (details) => _handleDoubleTap(details, scaleX, scaleY),
          child: QuranSvgRenderer(
            svgSource: _svgSource!,
            viewBox: _viewBox!,
            config: widget.config,
            semanticLabel: '${widget.riwayah.displayName} page ${widget.pageNumber}',
          ),
        );
      },
    );
  }

  void _handleTap(
    TapDownDetails details,
    double scaleX,
    double scaleY,
    BuildContext context,
  ) {
    if (widget.onAyahTap == null) return;

    final RenderBox box = context.findRenderObject() as RenderBox;
    final Offset local = box.globalToLocal(details.globalPosition);

    // Convert tap coordinates to page coordinates
    final double pageX = local.dx / scaleX;
    final double pageY = local.dy / scaleY;

    final QuranAyahBox? hitBox = _hitTestAyah(pageX, pageY);
    if (hitBox != null) {
      final QuranAyahReference ref = QuranAyahReference(
        riwayah: widget.riwayah,
        surahNumber: hitBox.surahNumber,
        ayahNumber: hitBox.ayahNumber,
        pageNumber: widget.pageNumber,
      );
      widget.onAyahTap!(ref);
    }
  }

  void _handleDoubleTap(
    TapDownDetails details,
    double scaleX,
    double scaleY,
  ) {
    if (widget.onAyahDoubleTap == null) return;
    // Double tap handling would mirror _handleTap coordinate conversion
    // Simplified for now - full implementation would use same logic
  }

  QuranAyahBox? _hitTestAyah(double pageX, double pageY) {
    // Simple bounding box hit test first (fast)
    for (final QuranAyahBox box in widget.ayahBoxes) {
      final List<QuranPoint>? points = box.polygonPoints;
      if (points != null && points.isNotEmpty) {
        if (_pointInPolygon(pageX, pageY, points)) {
          return box;
        }
      }
    }
    return null;
  }

  /// Ray-casting point-in-polygon test.
  bool _pointInPolygon(double x, double y, List<QuranPoint> polygon) {
    if (polygon.length < 3) return false;

    bool inside = false;
    for (int i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final double xi = polygon[i].x;
      final double yi = polygon[i].y;
      final double xj = polygon[j].x;
      final double yj = polygon[j].y;

      final bool intersect = ((yi > y) != (yj > y)) &&
          (x < (xj - xi) * (y - yi) / (yj - yi) + xi);
      if (intersect) inside = !inside;
    }
    return inside;
  }
}