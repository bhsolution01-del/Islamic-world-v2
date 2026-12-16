import 'package:flutter/material.dart';

import '../../../../app/app_router.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/feature_card.dart';

/// Secondary destinations on Home: recitations, bookmarks, downloads and
/// reminders. Every entry performs real navigation.
class MoreSection extends StatelessWidget {
  const MoreSection({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Column(
      children: <Widget>[
        FeatureCard(
          icon: Icons.graphic_eq,
          title: l10n.actionAudio,
          subtitle: l10n.audioFeatureDescription,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.audio),
        ),
        const SizedBox(height: AppSpacing.sm),
        FeatureCard(
          icon: Icons.bookmarks,
          title: l10n.actionBookmarks,
          subtitle: l10n.bookmarksFeatureDescription,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.bookmarks),
        ),
        const SizedBox(height: AppSpacing.sm),
        FeatureCard(
          icon: Icons.download,
          title: l10n.actionDownloads,
          subtitle: l10n.downloadsFeatureDescription,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.downloads),
        ),
        const SizedBox(height: AppSpacing.sm),
        FeatureCard(
          icon: Icons.notifications_none,
          title: l10n.actionNotifications,
          subtitle: l10n.notificationsFeatureDescription,
          onTap: () => Navigator.of(context).pushNamed(AppRoutes.notifications),
        ),
      ],
    );
  }
}
