import 'package:flutter/material.dart';

import '../../../../app/app_router.dart';
import '../../../../app/app_shell_scope.dart';
import '../../../../app/app_tabs.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/quick_action_card.dart';

/// Width of a single quick-action tile.
const double _tileWidth = 72;

/// Horizontal group of the four primary shortcuts.
///
/// Primary areas switch the shell tab directly (no duplicate route); Bookmarks
/// is pushed on top of the shell.
class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppShellScope? scope = AppShellScope.maybeOf(context);

    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.sm,
      children: <Widget>[
        _tile(
          icon: Icons.menu_book,
          label: l10n.actionQuran,
          onTap: () => scope?.selectTab(AppTab.quran),
        ),
        _tile(
          icon: Icons.access_time,
          label: l10n.actionPrayer,
          onTap: () => scope?.selectTab(AppTab.prayer),
        ),
        _tile(
          icon: Icons.explore,
          label: l10n.actionQibla,
          onTap: () => scope?.selectTab(AppTab.qibla),
        ),
        _tile(
          icon: Icons.toll,
          label: l10n.actionTasbih,
          onTap: () => scope?.selectTab(AppTab.tasbih),
        ),
      ],
    );
  }

  Widget _tile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: _tileWidth,
      child: QuickActionCard(icon: icon, label: label, onTap: onTap),
    );
  }
}
