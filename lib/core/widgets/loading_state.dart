import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';
import '../localization/app_localizations.dart';

/// Initial-load state: a calm progress indicator with an accessible label.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String label = message ?? l10n.stateLoading;

    return Center(
      child: Semantics(
        label: label,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: context.palette.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(label, style: context.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
