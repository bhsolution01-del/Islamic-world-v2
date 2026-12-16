import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_world/app/app.dart';
import 'package:islamic_world/core/services/app_bootstrap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Preferences become available in the test environment, and bootstrap runs
    // exactly as `main()` does - before the first frame.
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppBootstrap.initialize();
  });

  testWidgets('splash hands over to the shell and shows the first-run dashboard',
      (WidgetTester tester) async {
    await tester.pumpWidget(const IslamicWorldApp());
    await tester.pumpAndSettle();

    // Splash wordmark has been replaced by the shell.
    expect(find.text('ISLAMIC WORLD'), findsNothing);

    // Navigation shell is present.
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);

    // First-use state: the welcome panel sits above the dashboard.
    expect(find.text('Welcome to Islamic World'), findsOneWidget);
    expect(find.text('Next prayer'), findsOneWidget);
    expect(find.text('Continue reading'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    // Completing first run is a real transition to the normal state.
    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Islamic World'), findsNothing);
    expect(find.text('Next prayer'), findsOneWidget);
  });

  testWidgets('home leads to a complete settings foundation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const IslamicWorldApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings').first);
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Riwayah'), findsOneWidget);
    expect(find.text('About'), findsOneWidget);
    expect(find.text('Help'), findsOneWidget);
  });
}