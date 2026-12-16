import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../features/audio/presentation/audio_screen.dart';
import '../features/bookmarks/presentation/bookmarks_screen.dart';
import '../features/downloads/presentation/downloads_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/quran/presentation/dev/quran_render_lab_screen.dart';
import '../features/settings/presentation/about_screen.dart';
import '../features/settings/presentation/help_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'app_shell.dart';
import 'splash_screen.dart';
import 'unknown_route_screen.dart';

/// Centralised route names.
///
/// Route names are the only navigation contract in Part 0 - no third-party
/// routing package is required, and `Navigator` already supports everything the
/// app needs.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String shell = '/home';
  static const String settings = '/settings';
  static const String bookmarks = '/bookmarks';
  static const String downloads = '/downloads';
  static const String audio = '/audio';
  static const String notifications = '/notifications';
  static const String about = '/settings/about';
  static const String help = '/settings/help';

  /// Development-only surface for verifying KFQC SVG rendering.
  ///
  /// Never linked from any production UI: it must be navigated to explicitly
  /// (e.g. `Navigator.pushNamed(context, AppRoutes.quranRenderLab)`) while in a
  /// debug build, and resolves to [UnknownRouteScreen] in release.
  static const String quranRenderLab = '/dev/quran-render';
}

/// Builds routes for every screen in the app.
abstract final class AppRouter {
  /// `onGenerateRoute` handler for [MaterialApp].
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return _page(const SplashScreen(), settings);
      case AppRoutes.shell:
        return _page(const AppShell(), settings);
      case AppRoutes.settings:
        return _page(const SettingsScreen(), settings);
      case AppRoutes.bookmarks:
        return _page(const BookmarksScreen(), settings);
      case AppRoutes.downloads:
        return _page(const DownloadsScreen(), settings);
      case AppRoutes.audio:
        return _page(const AudioScreen(), settings);
      case AppRoutes.notifications:
        return _page(const NotificationsScreen(), settings);
      case AppRoutes.about:
        return _page(const AboutScreen(), settings);
      case AppRoutes.help:
        return _page(const HelpScreen(), settings);
      case AppRoutes.quranRenderLab:
        // Debug-only: the dev lab must not exist in release builds.
        return kDebugMode
            ? _page(const QuranRenderLabScreen(), settings)
            : _page(const UnknownRouteScreen(), settings);
      default:
        // Any unknown location gets a usable screen instead of a blank view.
        return _page(const UnknownRouteScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _page(Widget child, RouteSettings settings) {
    return MaterialPageRoute<dynamic>(
      builder: (BuildContext context) => child,
      settings: settings,
    );
  }
}
