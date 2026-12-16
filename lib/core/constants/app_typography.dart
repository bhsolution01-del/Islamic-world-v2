import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Centralised type system for Islamic World.
///
/// Only platform fonts (Roboto/SF) are used so the app stays dependency-free and
/// fast to render. Styles cover Display, Headline, Title, Body, Label and
/// Caption, plus a Navigation style and dedicated Arabic styles. The Quran
/// reader will manage its own Mushaf typography in a later phase.
abstract final class AppTypography {
  /// Fallback chain for Arabic glyphs. These fonts ship on the target platforms;
  /// no font files are bundled in Part 0.
  static const List<String> arabicFontFallback = <String>[
    'Noto Naskh Arabic',
    'Amiri',
    'Scheherazade New',
  ];

  // Display ------------------------------------------------------------------
  static const TextStyle displayLarge = TextStyle(
    fontSize: 34,
    height: 1.2,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  static const TextStyle displayMedium = TextStyle(
    fontSize: 28,
    height: 1.25,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.3,
  );

  // Headline -----------------------------------------------------------------
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 24,
    height: 1.3,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.2,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontSize: 21,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontSize: 19,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );

  // Title --------------------------------------------------------------------
  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    height: 1.35,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );

  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w600,
  );

  // Body ---------------------------------------------------------------------
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12.5,
    height: 1.45,
    fontWeight: FontWeight.w400,
  );

  // Label / Caption ----------------------------------------------------------
  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12.5,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.3,
  );

  static const TextStyle labelSmall = TextStyle(
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.4,
  );

  /// Caption: meta information such as dates and secondary descriptions.
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
  );

  /// Navigation: bottom navigation labels.
  static const TextStyle navigation = TextStyle(
    fontSize: 11.5,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  // Arabic -------------------------------------------------------------------
  static const TextStyle arabicBody = TextStyle(
    fontSize: 24,
    height: 1.9,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    fontFamilyFallback: arabicFontFallback,
  );

  static const TextStyle arabicDisplay = TextStyle(
    fontSize: 30,
    height: 1.8,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    fontFamilyFallback: arabicFontFallback,
  );

  /// Builds the themed [TextTheme] from the given [palette].
  static TextTheme textTheme(AppPalette palette) {
    final Color primaryText = palette.textPrimary;
    final Color mutedText = palette.textMuted;

    return TextTheme(
      displayLarge: displayLarge.copyWith(color: primaryText),
      displayMedium: displayMedium.copyWith(color: primaryText),
      headlineLarge: headlineLarge.copyWith(color: primaryText),
      headlineMedium: headlineMedium.copyWith(color: primaryText),
      headlineSmall: headlineSmall.copyWith(color: primaryText),
      titleLarge: titleLarge.copyWith(color: primaryText),
      titleMedium: titleMedium.copyWith(color: primaryText),
      titleSmall: titleSmall.copyWith(color: primaryText),
      bodyLarge: bodyLarge.copyWith(color: primaryText),
      bodyMedium: bodyMedium.copyWith(color: primaryText),
      bodySmall: bodySmall.copyWith(color: mutedText),
      labelLarge: labelLarge.copyWith(color: primaryText),
      labelMedium: labelMedium.copyWith(color: mutedText),
      labelSmall: labelSmall.copyWith(color: mutedText),
    );
  }
}
