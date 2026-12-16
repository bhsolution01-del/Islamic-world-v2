import 'package:flutter/material.dart';

import '../constants/app_palette.dart';
import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// Shared presentation for every full-panel state (empty, error, offline).
///
/// Keeps the four state components visually identical: same icon treatment,
/// same rhythm, same action layout. Public so states stay a few lines each.
class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accent,
    this.actions = const <Widget>[],
  });

  final IconData icon;
  final String title;
  final String message;

  /// Optional tint override (warning for offline, error for failures).
  final Color? accent;

  /// Optional action row; buttons wrap instead of overflowing.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final Color tint = accent ?? palette.primary;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxl,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizes.maxContentWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: AppSizes.iconContainer + AppSpacing.xl,
                height: AppSizes.iconContainer + AppSpacing.xl,
                decoration: BoxDecoration(
                  color: tint.withAlpha(28),
                  borderRadius: AppRadius.borderXl,
                ),
                child: Icon(icon, size: AppSizes.iconLg, color: tint),
              ),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.titleLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                message,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium
                    ?.copyWith(color: palette.textMuted),
              ),
              if (actions.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: actions,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
