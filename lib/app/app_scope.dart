import 'package:flutter/widgets.dart';

import '../core/services/app_settings.dart';

/// Exposes [AppSettings] to the whole widget tree.
///
/// Built once at the root of the app. Descendants read the current preferences
/// with [AppScope.of] and mutate them through the returned instance; every
/// listener rebuilds because the notifier is an [InheritedNotifier].
class AppScope extends InheritedNotifier<AppSettings> {
  const AppScope({
    super.key,
    required AppSettings notifier,
    required super.child,
  });

  /// The app-shell preferences.
  static AppSettings of(BuildContext context) {
    final AppScope? scope =
        context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    assert(scope?.notifier != null, 'AppScope notifier is null.');
    return scope!.notifier!;
  }

  /// The preferences, or null when [context] is outside [AppScope].
  static AppSettings? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppScope>()?.notifier;
  }
}
