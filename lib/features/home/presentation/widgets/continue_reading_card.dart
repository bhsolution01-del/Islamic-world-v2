import 'package:flutter/material.dart';

import '../../../../app/app_shell_scope.dart';
import '../../../../app/app_tabs.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/home_models.dart';
import 'pending_section_card.dart';

/// Shows the locally stored reading position, or its first-use state.
///
/// No Quran content is fabricated: the populated branch only ever renders a
/// [ContinueReadingInfo] supplied by the Quran feature.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key, required this.entry});

  final ContinueReadingInfo? entry;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppShellScope? scope = AppShellScope.maybeOf(context);
    final ContinueReadingInfo? info = entry;

    if (info == null) {
      return PendingSectionCard(
        icon: Icons.menu_book,
        title: l10n.continueReadingPendingTitle,
        body: l10n.continueReadingPendingBody,
        action: SecondaryButton(
          label: l10n.actionReadQuran,
          icon: Icons.menu_book,
          onPressed: () => scope?.selectTab(AppTab.quran),
        ),
      );
    }

    return AppCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  info.surahNameArabic,
                  style: AppTypography.arabicBody
                      .copyWith(color: context.palette.primary),
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(info.surahName, style: context.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.readingPosition(info.ayahNumber, info.pageNumber),
                  style: AppTypography.caption
                      .copyWith(color: context.palette.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Icon(
            Icons.chevron_right,
            size: AppSizes.iconLg,
            color: context.palette.textMuted,
          ),
        ],
      ),
    );
  }
}
