import 'package:flutter/material.dart';

import '../constants/app_spacing.dart';
import '../constants/app_sizes.dart';

/// Low-emphasis secondary action (retry, go back, open settings).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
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

    final OutlinedButton button = OutlinedButton(
      onPressed: onPressed,
      child: child,
    );

    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
