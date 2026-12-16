import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/localization/app_localizations.dart';
import '../core/services/app_settings.dart';
import '../core/services/service_locator.dart';
import 'app_router.dart';
import 'app_scope.dart';
import 'app_theme.dart';

/// Root widget of Islamic World.
///
/// Owns the persisted theme mode, localisation delegates and the route table.
/// It intentionally holds no business logic: preferences live in [AppSettings]
/// and are exposed to the tree through [AppScope].
class IslamicWorldApp extends StatelessWidget {
  const IslamicWorldApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AppSettings settings =
        ServiceLocator.instance.get<AppSettings>();

    return AppScope(
      notifier: settings,
      child: ListenableBuilder(
        listenable: settings,
        builder: (BuildContext context, _) {
          return MaterialApp(
            title: 'Islamic World',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: AppRouter.onGenerateRoute,
          );
        },
      ),
    );
  }
}