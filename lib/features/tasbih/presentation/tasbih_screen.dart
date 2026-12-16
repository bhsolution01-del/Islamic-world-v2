import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Tasbih feature entry.
///
/// The dhikr counter engine is intentionally out of scope at this stage; only
/// the entry point is established.
class TasbihScreen extends StatelessWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return FeatureBoundaryView(
      icon: Icons.toll,
      title: l10n.navTasbih,
      description: l10n.tasbihFeatureDescription,
    );
  }
}
