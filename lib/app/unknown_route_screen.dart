import 'package:flutter/material.dart';

import '../core/constants/app_spacing.dart';
import '../core/localization/app_localizations.dart';
import '../core/widgets/empty_state.dart';
import '../core/widgets/primary_button.dart';
import '../core/widgets/secondary_button.dart';
import 'app_router.dart';

/// Shown when a route does not exist.
///
/// Replaces Flutter's blank/undefined behaviour with something a user can act
/// on: go back, return to Home, or open Settings. No stack traces are exposed.
class UnknownRouteScreen extends StatelessWidget {
  const UnknownRouteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: EmptyState(
            icon: Icons.explore,
            title: l10n.errorPageTitle,
            message: l10n.errorPageBody,
            actions: <Widget>[
              PrimaryButton(
                label: l10n.actionHome,
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil(AppRoutes.shell, (_) => false),
              ),
              SecondaryButton(
                label: l10n.actionGoBack,
                onPressed: () {
                  final NavigatorState navigator = Navigator.of(context);
                  if (navigator.canPop()) {
                    navigator.pop();
                  } else {
                    navigator.pushNamedAndRemoveUntil(
                      AppRoutes.shell,
                      (_) => false,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
