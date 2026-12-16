import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/app_sizes.dart';

/// High-emphasis call to action.
///
/// Geometry, radius and type come from the theme's `FilledButtonThemeData`, so
/// the button never re-declares design tokens.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// When true the button fills the available width (used in panels/dialogs).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final Widget child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: AppSizes.iconMd),
              const SizedBox(width: AppSpacing.xs),
              Text(label),
            ],
          );

    final FilledButton button = FilledButton(
      onPressed: onPressed,
      child: child,
    );

    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
