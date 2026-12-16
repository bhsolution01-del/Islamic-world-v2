import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Audio (recitations) feature boundary.
class AudioScreen extends StatelessWidget {
  const AudioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.actionAudio),
      body: FeatureBoundaryView(
        icon: Icons.graphic_eq,
        title: l10n.actionAudio,
        description: l10n.audioFeatureDescription,
      ),
    );
  }
}
