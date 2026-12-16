import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Qibla feature entry.
///
/// Device sensors are not accessed at this stage; only the boundary is
/// established.
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return FeatureBoundaryView(
      icon: Icons.explore,
      title: l10n.navQibla,
      description: l10n.qiblaFeatureDescription,
    );
  }
}
