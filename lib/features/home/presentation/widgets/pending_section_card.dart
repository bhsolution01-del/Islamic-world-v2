import 'package:flutter/material.dart';

import '../../../../core/constants/app_radius.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_typography.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/widgets/app_card.dart';

/// Card shown inside a Home section when its data source has nothing yet.
///
/// States the current, factual situation and can offer a real action - it never
/// shows invented values.
class PendingSectionCard extends StatelessWidget {
  const PendingSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;

  /// Optional call to action rendered under the copy.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final Color iconColor = context.palette.primary;

    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: AppSizes.iconContainer,
            height: AppSizes.iconContainer,
            decoration: BoxDecoration(
              color: context.palette.surfaceVariant,
              borderRadius: AppRadius.borderMd,
            ),
            child: Icon(icon, size: AppSizes.iconLg, color: iconColor),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(title, style: context.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  body,
                  style: AppTypography.caption
                      .copyWith(color: context.palette.textMuted),
                ),
                if (action != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
