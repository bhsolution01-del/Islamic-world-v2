import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/primary_button.dart';

/// Dismissible welcome panel shown above the dashboard on first launch.
///
/// Completing it is a real, persisted action - the panel does not return on the
/// next launch.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onGetStarted});

  final VoidCallback onGetStarted;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: context.palette.primaryContainer,
                  borderRadius: AppRadius.borderMd,
                ),
                child: Icon(
                  Icons.auto_awesome,
                  size: 22,
                  color: context.isDarkMode
                      ? context.palette.textPrimary
                      : context.palette.primary,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.welcomeTitle,
                  style: context.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.welcomeBody,
            style: context.textTheme.bodyMedium
                ?.copyWith(color: context.palette.textMuted),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: l10n.actionGetStarted,
            onPressed: onGetStarted,
          ),
        ],
      ),
    );
  }
}
