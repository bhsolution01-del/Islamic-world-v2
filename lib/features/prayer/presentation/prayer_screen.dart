import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Prayer feature entry.
///
/// No prayer timings are computed or displayed at this stage - only the
/// architectural boundary is established.
class PrayerScreen extends StatelessWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return FeatureBoundaryView(
      icon: Icons.access_time,
      title: l10n.navPrayer,
      description: l10n.prayerFeatureDescription,
    );
  }
}
