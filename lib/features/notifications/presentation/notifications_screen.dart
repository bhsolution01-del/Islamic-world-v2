import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Notifications (reminders) feature boundary.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.actionNotifications),
      body: FeatureBoundaryView(
        icon: Icons.notifications_none,
        title: l10n.actionNotifications,
        description: l10n.notificationsFeatureDescription,
      ),
    );
  }
}
