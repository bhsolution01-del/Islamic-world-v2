/// Icon sizes, touch targets and other fixed dimensions for Islamic World.
abstract final class AppSizes {
  // Icon sizes ---------------------------------------------------------------
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;

  /// Container used behind feature/navigation icons.
  static const double iconContainer = 44;

  // Touch targets ------------------------------------------------------------
  /// Minimum interactive dimension recommended by Material and Apple HIG.
  static const double minTouchTarget = 48;

  /// Comfortable height for primary buttons.
  static const double buttonHeight = 52;

  /// Height of the bottom navigation bar including labels.
  static const double navBarHeight = 68;

  // Layout -------------------------------------------------------------------
  /// Maximum content width on very large phones so text stays readable.
  static const double maxContentWidth = 560;

  /// Size of the brand mark on the splash screen.
  static const double splashMark = 88;
}
