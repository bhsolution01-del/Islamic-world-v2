import 'package:flutter/material.dart';

import '../constants/app_palette.dart';
import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// A single settings row.
///
/// Interactive rows (those with [onTap]) show a chevron and behave like buttons
/// for assistive technologies. Rows without [onTap] are informational: no
/// chevron, no ripple, and they are announced as plain text - so the list never
/// promises an interaction that does not exist.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.value,
    this.onTap,
  });

  final IconData icon;
  final String title;

  /// Short explanation of what the setting controls.
  final String? subtitle;

  /// Trailing value summary (e.g. the active language).
  final String? value;

  /// When null the tile is informational and not tappable.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool interactive = onTap != null;

    final Widget content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
        child: Row(
          children: <Widget>[
            Container(
              width: AppSizes.iconContainer - 8,
              height: AppSizes.iconContainer - 8,
              decoration: BoxDecoration(
                color: palette.surfaceVariant,
                borderRadius: AppRadius.borderSm,
              ),
              child: Icon(icon, size: AppSizes.iconMd, color: palette.primary),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(title, style: context.textTheme.titleSmall),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            if (value != null) ...<Widget>[
              const SizedBox(width: AppSpacing.sm),
              Text(
                value!,
                style: context.textTheme.labelMedium,
              ),
            ],
            if (interactive) ...<Widget>[
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                size: AppSizes.iconLg,
                color: palette.textMuted,
              ),
            ],
          ],
        ),
      ),
    );

    if (!interactive) {
      return content;
    }

    return Semantics(
      button: true,
      label: value == null ? title : '$title, $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderLg,
        child: content,
      ),
    );
  }
}
