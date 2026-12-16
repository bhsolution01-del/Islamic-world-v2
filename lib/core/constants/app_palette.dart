import 'package:flutter/material.dart';
import 'app_palette.dart';

import 'app_colors.dart';

/// Semantic colour tokens for Islamic World.
///
/// Exposed as a [ThemeExtension] so that any widget can read the *meaning* of a
/// colour (primary, surface, muted text, divider, ...) instead of a raw hex
/// value. This is what keeps light/dark themes consistent and makes future
/// reading themes (e.g. sepia Mushaf themes) a drop-in addition.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textMuted,
    required this.divider,
    required this.success,
    required this.warning,
    required this.error,
    required this.onError,
    required this.goldGradientStart,
    required this.goldGradientEnd,
    required this.shadow,
  });

  /// Brand primary (dark green in light mode, lifted green in dark mode).
  final Color primary;
  final Color onPrimary;

  /// Soft tinted container derived from the primary brand colour.
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// Brand secondary (gold). Used as an accent, never as a dominant fill.
  final Color secondary;
  final Color onSecondary;

  /// High-emphasis accent gold used for small highlights.
  final Color accent;
  final Color onAccent;

  /// Page background.
  final Color background;

  /// Elevated card/sheet surface.
  final Color surface;

  /// Subtle filled surface for chips and secondary containers.
  final Color surfaceVariant;

  /// Default text colour.
  final Color textPrimary;

  /// De-emphasised text (captions, meta information).
  final Color textMuted;

  /// Hairline separators.
  final Color divider;

  final Color success;
  final Color warning;
  final Color error;
  final Color onError;

  /// Endpoints of the subtle gold detail used by brand marks.
  final Color goldGradientStart;
  final Color goldGradientEnd;

  /// Neutral shadow colour, kept very soft for the calm aesthetic.
  final Color shadow;

  /// Light theme tokens.
  static const AppPalette light = AppPalette(
    primary: AppColors.darkGreen,
    onPrimary: AppColors.white,
    primaryContainer: Color(0xFFE3EDE7),
    onPrimaryContainer: AppColors.darkGreen,
    secondary: AppColors.gold,
    onSecondary: AppColors.darkGreen,
    accent: AppColors.accentGold,
    onAccent: AppColors.darkGreen,
    background: AppColors.lightBackground,
    surface: AppColors.white,
    surfaceVariant: AppColors.mist,
    textPrimary: AppColors.ink,
    textMuted: AppColors.slate,
    divider: AppColors.border,
    success: AppColors.successLight,
    warning: AppColors.warningLight,
    error: AppColors.errorLight,
    onError: AppColors.white,
    goldGradientStart: AppColors.gold,
    goldGradientEnd: AppColors.accentGold,
    shadow: Color(0x14000000),
  );

  /// Dark theme tokens - an intentional deep green/near-black foundation,
  /// not a simple inversion of the light theme.
  static const AppPalette dark = AppPalette(
    primary: AppColors.sageGreen,
    onPrimary: AppColors.nightGreen,
    primaryContainer: AppColors.nightSurfaceVariant,
    onPrimaryContainer: AppColors.cloud,
    secondary: AppColors.gold,
    onSecondary: AppColors.nightGreen,
    accent: AppColors.accentGold,
    onAccent: AppColors.nightGreen,
    background: AppColors.nightGreen,
    surface: AppColors.nightSurface,
    surfaceVariant: AppColors.nightSurfaceVariant,
    textPrimary: AppColors.cloud,
    textMuted: AppColors.mistMuted,
    divider: AppColors.nightBorder,
    success: AppColors.successDark,
    warning: AppColors.warningDark,
    error: AppColors.errorDark,
    onError: AppColors.nightGreen,
    goldGradientStart: AppColors.gold,
    goldGradientEnd: AppColors.accentGold,
    shadow: Color(0x66000000),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? accent,
    Color? onAccent,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? textPrimary,
    Color? textMuted,
    Color? divider,
    Color? success,
    Color? warning,
    Color? error,
    Color? onError,
    Color? goldGradientStart,
    Color? goldGradientEnd,
    Color? shadow,
  }) {
    return AppPalette(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      goldGradientStart: goldGradientStart ?? this.goldGradientStart,
      goldGradientEnd: goldGradientEnd ?? this.goldGradientEnd,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primaryContainer: Color.lerp(primaryContainer, other.primaryContainer, t)!,
      onPrimaryContainer:
          Color.lerp(onPrimaryContainer, other.onPrimaryContainer, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      onSecondary: Color.lerp(onSecondary, other.onSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceVariant: Color.lerp(surfaceVariant, other.surfaceVariant, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
      goldGradientStart:
          Color.lerp(goldGradientStart, other.goldGradientStart, t)!,
      goldGradientEnd: Color.lerp(goldGradientEnd, other.goldGradientEnd, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}
