import 'package:flutter/material.dart';
import '../constants/app_palette.dart';

import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// Establishes a clean architectural entry point for a feature.
///
/// Part 1 owns navigation and visual language only: the view states what the
/// feature is for, in product language, and never claims functionality that
/// does not exist. Each feature's dedicated phase replaces this screen.
class FeatureBoundaryView extends StatelessWidget {
  const FeatureBoundaryView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;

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
                width: AppSizes.iconContainer + AppSpacing.xxl,
                height: AppSizes.iconContainer + AppSpacing.xxl,
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: AppRadius.borderXl,
                ),
                child: Icon(
                  icon,
                  size: AppSizes.iconXl,
                  color: context.isDarkMode
                      ? palette.textPrimary
                      : palette.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                description,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium
                    ?.copyWith(color: palette.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
