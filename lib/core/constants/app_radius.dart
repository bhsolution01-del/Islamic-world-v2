import 'package:flutter/widgets.dart';

/// Corner radius scale for Islamic World.
///
/// The brand leans towards generous, soft corners - never fully square, never
/// bubble-shaped - so that surfaces feel calm and premium.
abstract final class AppRadius {
  /// 8 - small controls (chips, tags).
  static const double xs = 8;

  /// 12 - inputs and small buttons.
  static const double sm = 12;

  /// 16 - default card radius.
  static const double md = 16;

  /// 20 - large cards.
  static const double lg = 20;

  /// 28 - hero cards and sheets.
  static const double xl = 28;

  /// Effectively fully rounded (pills).
  static const double pill = 999;

  // Ready-made [BorderRadius] values to avoid repeated boilerplate.
  static const BorderRadius borderXs = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius borderPill = BorderRadius.all(Radius.circular(pill));

  /// Rounded top corners used by bottom sheets.
  static const BorderRadius sheet =
      BorderRadius.vertical(top: Radius.circular(xl));
}
