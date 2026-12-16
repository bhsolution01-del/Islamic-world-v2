import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_elevation.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import 'quran_render_config.dart';
import 'quran_svg_view_box.dart';

/// Turns a validated KFQC SVG document into Flutter widgets.
///
/// This layer knows nothing about repositories, riwayahs or file paths — it is
/// handed an already-loaded SVG string and its parsed [QuranSvgViewBox] by
/// `QuranSvgPage`, and is responsible for exactly three things:
///
/// 1. **Proportional layout.** The box is sized from the document's *actual*
///    viewBox (`width / height`), never from a generic screen ratio, so the page
///    is never stretched, never distorted and never cropped.
/// 2. **Faithful vector output.** The source string is handed to
///    [SvgPicture.string] unchanged — transforms, `viewBox`, path geometry and
///    the invisible `ayahPolygon` hit-test metadata are preserved, and no
///    colour filter, inversion or blend mode is ever applied (§24).
/// 3. **Substrate presentation.** Dark ink on a transparent page is drawn on a
///    paper-coloured surface taken from [QuranRenderConfig]; that surface is
///    surrounding UI, not part of the artwork.
class QuranSvgRenderer extends StatelessWidget {
  const QuranSvgRenderer({
    super.key,
    required this.svgSource,
    required this.viewBox,
    this.config = const QuranRenderConfig(),
    this.semanticLabel,
  });

  /// The byte-identical contents of the page's `NNN.svg`.
  final String svgSource;

  /// The page's parsed root viewBox.
  final QuranSvgViewBox viewBox;

  final QuranRenderConfig config;

  final String? semanticLabel;

  /// Computes the largest box of the page's intrinsic aspect ratio that fits
  /// inside [available]. Falls back to the document's own natural size when the
  /// incoming constraints are unusable — still derived from the viewBox, never
  /// from a hard-coded ratio.
  @visibleForTesting
  static Size fitWithin(Size available, QuranSvgViewBox viewBox) {
    final double ratio = viewBox.aspectRatio;
    if (!ratio.isFinite || ratio <= 0) {
      return Size(viewBox.width, viewBox.height);
    }
    if (!available.width.isFinite ||
        !available.height.isFinite ||
        available.width <= 0 ||
        available.height <= 0) {
      return Size(viewBox.width, viewBox.height);
    }

    final double width = available.width;
    final double heightFromWidth = width / ratio;
    if (heightFromWidth <= available.height) {
      return Size(width, heightFromWidth);
    }
    return Size(available.height * ratio, available.height);
  }

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = Theme.of(context).brightness;
    final Color surface = config.pageSurfaceOf(brightness);
    final BorderRadius radius = BorderRadius.circular(config.frameRadius);
    final String label = semanticLabel ?? config.semanticLabel ?? '';

    return Semantics(
      image: true,
      label: label,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final Size box = fitWithin(
            Size(constraints.maxWidth, constraints.maxHeight),
            viewBox,
          );

          return Center(
            child: Container(
              width: box.width,
              height: box.height,
              decoration: BoxDecoration(
                color: surface,
                borderRadius: radius,
                border: config.showFrame
                    ? Border.all(color: context.palette.divider)
                    : null,
                boxShadow:
                    config.showFrame ? AppElevation.soft(context.palette.shadow) : null,
              ),
              child: ClipRRect(
                borderRadius: radius,
                // RepaintBoundary keeps the page from re-rasterising when
                // unrelated parts of the screen rebuild (§25).
                child: RepaintBoundary(
                  child: SvgPicture.string(
                    svgSource,
                    width: box.width,
                    height: box.height,
                    fit: BoxFit.contain,
                    alignment: Alignment.center,
                    excludeFromSemantics: true,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
