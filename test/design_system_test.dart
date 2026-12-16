import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_world/core/constants/app_palette.dart';
import 'package:islamic_world/core/constants/app_typography.dart';

void main() {
  group('AppPalette', () {
    test('light and dark palettes expose the brand colours', () {
      expect(AppPalette.light.primary, const Color(0xFF1A3A2E));
      expect(AppPalette.light.secondary, const Color(0xFFD4A574));
      expect(AppPalette.light.accent, const Color(0xFFE8B857));
      expect(AppPalette.light.background, const Color(0xFFF9FAFB));

      // Dark theme is an intentional deep-green foundation, not an inversion.
      expect(AppPalette.dark.background, const Color(0xFF0B1A14));
      expect(AppPalette.dark.secondary, AppPalette.light.secondary);
    });

    test('copyWith replaces only the requested token', () {
      final AppPalette palette = AppPalette.light.copyWith(success: Colors.pink);
      expect(palette.success, Colors.pink);
      expect(palette.primary, AppPalette.light.primary);
    });

    test('lerp returns the target palette at t == 1', () {
      final AppPalette result = AppPalette.light.lerp(AppPalette.dark, 1);
      expect(result.background, AppPalette.dark.background);
    });
  });

  group('AppTypography', () {
    test('builds a text theme tinted with the palette text colour', () {
      final TextTheme theme = AppTypography.textTheme(AppPalette.dark);
      expect(theme.displayLarge?.color, AppPalette.dark.textPrimary);
      expect(theme.bodySmall?.color, AppPalette.dark.textMuted);
    });
  });
}
