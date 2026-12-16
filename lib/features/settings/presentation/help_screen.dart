import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/build_context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_top_bar.dart';

/// Offline help: how to move around the app and where preferences live.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: l10n.settingHelp),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.horizontalPadding,
          AppSpacing.md,
          context.horizontalPadding,
          AppSpacing.xxl,
        ),
        children: <Widget>[
          _HelpCard(title: l10n.helpTitle, body: l10n.helpBody),
          _HelpCard(
            title: l10n.helpAppearanceTitle,
            body: l10n.helpAppearanceBody,
          ),
          _HelpCard(title: l10n.helpStorageTitle, body: l10n.helpStorageBody),
        ],
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  const _HelpCard({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(title, style: context.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              body,
              style: context.textTheme.bodyMedium
                  ?.copyWith(color: context.palette.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
