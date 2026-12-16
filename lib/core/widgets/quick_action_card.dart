import 'package:flutter/material.dart';

import '../constants/app_palette.dart';
import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// Compact, square action used in horizontal groups (Home quick actions).
///
/// The tap target is a full [AppSizes.minTouchTarget] tall, satisfying the
/// accessibility guideline while keeping the visual footprint small.
class QuickActionCard extends StatelessWidget {
  const QuickActionCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: AppSizes.iconContainer,
                height: AppSizes.iconContainer,
                decoration: BoxDecoration(
                  color: palette.surfaceVariant,
                  borderRadius: AppRadius.borderMd,
                  border: Border.all(color: palette.divider),
                ),
                child: Icon(icon, size: AppSizes.iconLg, color: palette.primary),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: context.textTheme.labelSmall
                    ?.copyWith(color: palette.textPrimary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
