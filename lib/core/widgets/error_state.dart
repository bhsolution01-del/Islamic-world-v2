import 'package:flutter/material.dart';

import '../extensions/build_context_extensions.dart';
import '../localization/app_localizations.dart';
import 'secondary_button.dart';
import 'state_panel.dart';

/// Failure state. Always offers a way forward and never shows a stack trace.
class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    this.title,
    this.message,
    this.onRetry,
    this.onOpenSettings,
  });

  final String? title;
  final String? message;

  /// Re-run the failed operation.
  final VoidCallback? onRetry;

  /// Jump straight to Settings - useful when the cause is a missing preference.
  final VoidCallback? onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return StatePanel(
      icon: Icons.error_outline,
      title: title ?? l10n.stateErrorTitle,
      message: message ?? l10n.stateErrorBody,
      accent: context.palette.error,
      actions: <Widget>[
        if (onRetry != null)
          SecondaryButton(label: l10n.actionRetry, onPressed: onRetry!),
        if (onOpenSettings != null)
          SecondaryButton(
            label: l10n.actionOpenSettings,
            onPressed: onOpenSettings!,
          ),
      ],
    );
  }
}
