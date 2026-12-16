import 'package:flutter/material.dart';

import '../constants/app_palette.dart';
import '../extensions/build_context_extensions.dart';

/// The Islamic World top app bar.
///
/// Centralises the app-bar appearance instead of relying on
/// `ThemeData.appBarTheme`, whose parameter type has changed between Flutter
/// releases. Screens use this widget so the header looks identical everywhere.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({super.key, required this.title});

  final String title;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return AppBar(
      title: Text(title),
      titleTextStyle: context.textTheme.titleLarge,
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: palette.textPrimary,
      iconTheme: IconThemeData(color: palette.textPrimary),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    );
  }
}
