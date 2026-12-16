import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_palette.dart';
import '../core/constants/app_radius.dart';
import '../core/constants/app_sizes.dart';
import '../core/constants/app_spacing.dart';
import '../core/constants/app_typography.dart';

/// Builds the Islamic World [ThemeData] for both light and dark modes.
///
/// Both themes share the same token system ([AppPalette]); only the token values
/// differ. Dark mode is an intentional deep green/near-black design rather than
/// an inverted light theme.
abstract final class AppTheme {
  /// Light theme.
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  /// Dark theme.
  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final ColorScheme scheme = _colorScheme(palette, brightness);
    final TextTheme textTheme = AppTypography.textTheme(palette);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[palette],
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      dividerColor: palette.divider,
      iconTheme: IconThemeData(
        color: palette.textPrimary,
        size: AppSizes.iconLg,
      ),
      dividerTheme: DividerThemeData(
        color: palette.divider,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: palette.primaryContainer,
        elevation: 0,
        height: AppSizes.navBarHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return IconThemeData(
              size: AppSizes.iconLg,
              color: selected
                  ? (isDark ? palette.textPrimary : palette.primary)
                  : palette.textMuted,
            );
          },
        ),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) {
            final bool selected = states.contains(WidgetState.selected);
            return AppTypography.navigation.copyWith(
              color: selected
                  ? (isDark ? palette.textPrimary : palette.primary)
                  : palette.textMuted,
            );
          },
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        modalBackgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: palette.divider,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? palette.surfaceVariant : palette.primary,
        contentTextStyle: AppTypography.bodyMedium.copyWith(
          color: isDark ? palette.textPrimary : palette.onPrimary,
        ),
        actionTextColor: palette.accent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
        linearTrackColor: palette.surfaceVariant,
        circularTrackColor: palette.surfaceVariant,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.textMuted,
        textColor: palette.textPrimary,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      filledButtonTheme:
          FilledButtonThemeData(style: _filledButtonStyle(palette)),
      elevatedButtonTheme:
          ElevatedButtonThemeData(style: _filledButtonStyle(palette)),
      outlinedButtonTheme:
          OutlinedButtonThemeData(style: _outlinedButtonStyle(palette)),
      textButtonTheme: TextButtonThemeData(style: _textButtonStyle(palette)),
    );
  }

  /// Shared geometry and typography for solid buttons.
  static ButtonStyle _filledButtonStyle(AppPalette palette) {
    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? palette.primary.withAlpha(90)
            : palette.primary,
      ),
      foregroundColor: WidgetStateProperty.resolveWith<Color>(
        (Set<WidgetState> states) => states.contains(WidgetState.disabled)
            ? palette.onPrimary.withAlpha(180)
            : palette.onPrimary,
      ),
      overlayColor:
          WidgetStatePropertyAll<Color>(palette.onPrimary.withAlpha(24)),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, AppSizes.buttonHeight),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(AppTypography.labelLarge),
    );
  }

  /// Outlined secondary action (used for retry and low-emphasis actions).
  static ButtonStyle _outlinedButtonStyle(AppPalette palette) {
    return ButtonStyle(
      foregroundColor: WidgetStatePropertyAll<Color>(palette.primary),
      overlayColor:
          WidgetStatePropertyAll<Color>(palette.primary.withAlpha(20)),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: palette.divider),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, AppSizes.buttonHeight),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(AppTypography.labelLarge),
    );
  }

  /// Text-only action (used by section headers).
  static ButtonStyle _textButtonStyle(AppPalette palette) {
    return ButtonStyle(
      foregroundColor: WidgetStatePropertyAll<Color>(palette.primary),
      overlayColor:
          WidgetStatePropertyAll<Color>(palette.primary.withAlpha(20)),
      padding: const WidgetStatePropertyAll<EdgeInsets>(
        EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      textStyle: WidgetStatePropertyAll<TextStyle>(AppTypography.labelMedium),
    );
  }

  static ColorScheme _colorScheme(AppPalette palette, Brightness brightness) {
    return ColorScheme.fromSeed(
      seedColor: AppColors.darkGreen,
      brightness: brightness,
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.secondary,
      onSecondary: palette.onSecondary,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      error: palette.error,
      onError: palette.onError,
    ).copyWith(
      primaryContainer: palette.primaryContainer,
      onPrimaryContainer: palette.onPrimaryContainer,
      tertiary: palette.accent,
      onTertiary: palette.onAccent,
      surfaceContainerHighest: palette.surfaceVariant,
      onSurfaceVariant: palette.textMuted,
      outline: palette.divider,
      outlineVariant: palette.divider,
    );
  }
}
