import 'package:flutter/material.dart';

import '../../../../app/app_router.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/date_formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/home_models.dart';
import 'pending_section_card.dart';

/// Shows the next prayer, or its setup state when none has been configured.
///
/// No prayer time is ever estimated or hard-coded - the populated branch only
/// renders a [NextPrayerInfo] supplied by the prayer feature.
class NextPrayerCard extends StatelessWidget {
  const NextPrayerCard({super.key, required this.prayer});

  final NextPrayerInfo? prayer;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final NextPrayerInfo? info = prayer;

    if (info == null) {
      return PendingSectionCard(
        icon: Icons.access_time,
        title: l10n.nextPrayerPendingTitle,
        body: l10n.nextPrayerPendingBody,
        action: SecondaryButton(
          label: l10n.actionOpenSettings,
          icon: Icons.settings,
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.settings),
        ),
      );
    }

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(info.name, style: context.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  DateFormatters.clock(info.time),
                  style: context.textTheme.displayMedium,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: context.palette.surfaceVariant,
              borderRadius: AppRadius.borderPill,
            ),
            child: Text(
              l10n.remainingTime(info.remaining),
              style: AppTypography.labelMedium
                  .copyWith(color: context.palette.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
