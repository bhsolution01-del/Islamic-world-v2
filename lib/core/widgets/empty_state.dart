import 'package:flutter/material.dart';

import '../localization/app_localizations.dart';
import 'secondary_button.dart';
import 'state_panel.dart';

/// "Nothing here yet" state with a product-level explanation and actions.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actions = const <Widget>[],
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return StatePanel(
      icon: icon,
      title: title,
      message: message,
      actions: actions,
    );
  }
}

/// Offline state: the shell stays usable, content comes from the device.
class OfflineState extends StatelessWidget {
  const OfflineState({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return StatePanel(
      icon: Icons.cloud_off,
      title: l10n.stateOfflineTitle,
      message: l10n.stateOfflineBody,
      accent: Theme.of(context).colorScheme.error,
      actions: <Widget>[
        if (onRetry != null)
          SecondaryButton(label: l10n.actionRetry, onPressed: onRetry!),
      ],
    );
  }
}
