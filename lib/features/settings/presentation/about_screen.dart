import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/build_context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';

/// About screen: factual, offline, always true of this application.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: l10n.settingAbout),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.horizontalPadding,
          AppSpacing.md,
          context.horizontalPadding,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(l10n.appTitle, style: context.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.appTagline,
                  style: context.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(l10n.aboutBody, style: context.textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  l10n.aboutEnvironmentTitle,
                  style: context.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.aboutEnvironmentBody,
                  style: context.textTheme.bodyMedium
                      ?.copyWith(color: context.palette.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
