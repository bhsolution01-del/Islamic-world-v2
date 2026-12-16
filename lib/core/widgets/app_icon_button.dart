import 'package:flutter/material.dart';

import '../constants/app_radius.dart';
import '../constants/app_sizes.dart';
import '../extensions/build_context_extensions.dart';

/// Themed icon button with a guaranteed 48 dp touch target and a required
/// tooltip so screen readers always announce its purpose.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    this.onPressed,
    this.size = AppSizes.iconLg,
    this.filled = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  /// Renders the icon inside a soft circular container (used in headers).
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Widget glyph = filled
        ? Container(
            width: AppSizes.iconContainer,
            height: AppSizes.iconContainer,
            decoration: BoxDecoration(
              color: context.palette.surfaceVariant,
              borderRadius: AppRadius.borderPill,
              border: Border.all(color: context.palette.divider),
            ),
            child: Icon(icon, size: AppSizes.iconMd),
          )
        : Icon(icon, size: size);

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: glyph,
      color: context.palette.textPrimary,
      iconSize: AppSizes.iconLg,
      constraints: const BoxConstraints(
        minWidth: AppSizes.minTouchTarget,
        minHeight: AppSizes.minTouchTarget,
      ),
    );
  }
}
