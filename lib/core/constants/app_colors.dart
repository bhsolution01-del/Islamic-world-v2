import 'package:flutter/widgets.dart';

/// Raw pigments for the Islamic World brand.
///
/// These values are the single source of truth for colour *values*. Widgets and
/// screens must never reference this class directly - they consume the semantic
/// tokens exposed by `AppPalette` (see `app_palette.dart`) so that both themes
/// stay consistent and easy to evolve.
abstract final class AppColors {
  /// Primary brand colour.
  static const Color darkGreen = Color(0xFF1A3A2E);

  /// Secondary brand colour (gold accent).
  static const Color gold = Color(0xFFD4A574);

  /// Tertiary/accent gold, used sparingly for emphasis.
  static const Color accentGold = Color(0xFFE8B857);

  static const Color white = Color(0xFFFFFFFF);

  /// Neutral page background for the light theme.
  static const Color lightBackground = Color(0xFFF9FAFB);

  // ---------------------------------------------------------------------------
  // Supporting neutrals (light theme).
  // ---------------------------------------------------------------------------

  /// High-contrast ink used for primary text on light surfaces.
  static const Color ink = Color(0xFF14261D);

  /// Muted text on light surfaces.
  static const Color slate = Color(0xFF6B7A72);

  /// Subtle filled surface used for chips and secondary containers.
  static const Color mist = Color(0xFFF1F3F5);

  /// Hairline dividers and borders.
  static const Color border = Color(0xFFE5E7EB);

  // ---------------------------------------------------------------------------
  // Deep green / near-black foundation (dark theme).
  // ---------------------------------------------------------------------------

  static const Color nightGreen = Color(0xFF0B1A14);
  static const Color nightSurface = Color(0xFF12241C);
  static const Color nightSurfaceVariant = Color(0xFF1A3126);
  static const Color nightBorder = Color(0xFF23402F);

  /// Lifted green used as the primary role in dark mode for comfortable contrast.
  static const Color sageGreen = Color(0xFF6EA88C);

  /// Primary text on dark surfaces.
  static const Color cloud = Color(0xFFEAF2EE);

  /// Muted text on dark surfaces.
  static const Color mistMuted = Color(0xFF9FB3A9);

  // ---------------------------------------------------------------------------
  // Feedback colours.
  // ---------------------------------------------------------------------------

  static const Color successLight = Color(0xFF2E7D5B);
  static const Color successDark = Color(0xFF4CAF82);
  static const Color warningLight = Color(0xFFC9871F);
  static const Color warningDark = Color(0xFFE0A64B);
  static const Color errorLight = Color(0xFFC0392B);
  static const Color errorDark = Color(0xFFE57373);
}
