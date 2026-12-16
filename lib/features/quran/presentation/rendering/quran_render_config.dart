import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';

/// Rendering options for a KFQC Mushaf page.
///
/// The config governs only the **surrounding substrate** — the paper the page is
/// drawn on, its corner radius and its semantic label. It never alters the SVG's
/// own colours: the Mushaf artwork stays exactly as supplied (see the renderer).
@immutable
class QuranRenderConfig {
  const QuranRenderConfig({
    this.lightPageSurface = const Color(0xFFFCFBF8),
    this.darkPageSurface = const Color(0xFFE8E4DA),
    this.frameRadius = AppRadius.sm,
    this.showFrame = true,
    this.semanticLabel,
  });

  /// Paper colour behind the page in the light theme.
  ///
  /// KFQC pages carry dark ink (`#231f20`) on a **transparent** background, so
  /// a light substrate is what keeps them legible.
  final Color lightPageSurface;

  /// Paper colour behind the page in the dark theme.
  ///
  /// Deliberately still a light paper — merely dimmed so the page does not
  /// glow. The ink is dark, so darkening the paper would destroy contrast.
  /// This affects the surrounding UI only, never the artwork itself.
  final Color darkPageSurface;

  /// Corner radius of the page substrate.
  final double frameRadius;

  /// Whether the page gets a hairline border and a soft shadow.
  final bool showFrame;

  /// Optional accessible name announced for the rendered page.
  final String? semanticLabel;

  /// The substrate colour for the current theme brightness.
  Color pageSurfaceOf(Brightness brightness) {
    return brightness == Brightness.dark ? darkPageSurface : lightPageSurface;
  }
}
