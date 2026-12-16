import 'package:flutter/widgets.dart';

import 'app_tabs.dart';

/// Exposes tab selection to descendants of the app shell.
///
/// The Home screen uses this to deep-link into a primary area (for example the
/// "Read Quran" quick action) without pushing a duplicate route on top of the
/// shell.
class AppShellScope extends InheritedWidget {
  const AppShellScope({
    super.key,
    required this.selectTab,
    required super.child,
  });

  /// Requests that the shell switches to [tab].
  final ValueChanged<AppTab> selectTab;

  /// Nearest scope, or null when the widget is not inside the app shell.
  static AppShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppShellScope>();
  }

  @override
  bool updateShouldNotify(AppShellScope oldWidget) {
    return selectTab != oldWidget.selectTab;
  }
}
