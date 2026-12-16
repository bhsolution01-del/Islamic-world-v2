import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/services/app_bootstrap.dart';

/// Entry point of Islamic World.
///
/// Startup work runs before the first frame, so the splash screen only has to
/// wait for navigation to be ready - never for an artificial timer.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppBootstrap.initialize();

  if (!kDebugMode) {
    // In release, a failing widget must never surface a red error screen or a
    // raw stack trace to the user.
    ErrorWidget.builder = (FlutterErrorDetails _) => const _QuietBuildError();
  }

  runApp(const IslamicWorldApp());
}

/// Neutral placeholder shown when a widget fails to build in release.
class _QuietBuildError extends StatelessWidget {
  const _QuietBuildError();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
