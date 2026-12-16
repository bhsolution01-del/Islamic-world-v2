import 'package:flutter/material.dart';

import '../constants/app_palette.dart';

/// Ergonomic access to theme tokens from any widget.
///
/// Prefer these getters over `Theme.of(context)` chains so screens stay short
/// and the semantic token system is used consistently.
extension AppThemeContext on BuildContext {
  /// Semantic colour tokens for the active theme.
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;

  /// Material colour scheme derived from the same tokens.
  ColorScheme get colorScheme => Theme.of(this).colorScheme;

  /// Themed text styles.
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Whether the active theme is dark.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Safe-area insets, respecting notches and the dynamic island.
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);

  /// Keyboard inset, useful when laying out forms.
  double get keyboardInset => MediaQuery.viewInsetsOf(this).bottom;

  /// Horizontal page padding that scales for larger screens.
  double get horizontalPadding => MediaQuery.sizeOf(this).width >= 600 ? 24 : 16;
}
