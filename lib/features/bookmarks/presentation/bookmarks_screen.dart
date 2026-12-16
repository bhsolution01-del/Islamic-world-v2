import 'package:flutter/material.dart';

import '../../../core/localization/app_localizations.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/feature_boundary_view.dart';

/// Bookmarks feature boundary.
class BookmarksScreen extends StatelessWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return Scaffold(
      appBar: AppTopBar(title: l10n.actionBookmarks),
      body: FeatureBoundaryView(
        icon: Icons.bookmarks,
        title: l10n.actionBookmarks,
        description: l10n.bookmarksFeatureDescription,
      ),
    );
  }
}
