import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// A titled group of settings rows rendered inside a single surface.
///
/// Hairline separators are inserted between rows automatically, so screens only
/// ever declare the rows themselves.
class SettingsSection extends StatelessWidget {
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final List<Widget> rows = <Widget>[];
    for (int index = 0; index < children.length; index++) {
      if (index > 0) {
        rows.add(const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg));
      }
      rows.add(children[index]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.textTheme.labelMedium
                ?.copyWith(letterSpacing: 0.8),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.surface,
            borderRadius: AppRadius.borderLg,
            border: Border.all(
              color: context.palette.divider.withAlpha(
                context.isDarkMode ? 120 : 180,
              ),
            ),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }
}
