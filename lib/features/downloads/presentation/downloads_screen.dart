import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Downloads feature boundary.
class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.actionDownloads),
      body: FeatureBoundaryView(
        icon: Icons.download,
        title: l10n.actionDownloads,
        description: l10n.downloadsFeatureDescription,
      ),
    );
  }
}
