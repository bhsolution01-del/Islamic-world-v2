/// Consistent spacing scale for Islamic World.
///
/// Every gap, padding and margin in the application should come from this
/// scale so the rhythm of the UI stays coherent across features.
abstract final class AppSpacing {
  /// 4 - hairline gap between tightly related elements.
  static const double xxs = 4;

  /// 8 - small gap.
  static const double xs = 8;

  /// 12 - compact gap.
  static const double sm = 12;

  /// 16 - default gap.
  static const double md = 16;

  /// 20 - comfortable gap / default horizontal screen padding.
  static const double lg = 20;

  /// 24 - section padding.
  static const double xl = 24;

  /// 32 - large section separation.
  static const double xxl = 32;

  /// 40 - screen-level separation.
  static const double xxxl = 40;

  /// 48 - hero spacing.
  static const double huge = 48;

  /// 64 - maximum rhythm unit.
  static const double giant = 64;

  /// Default horizontal padding applied to screen content.
  static const double screenPadding = lg;
}
