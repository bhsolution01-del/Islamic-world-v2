import 'package:flutter/material.dart';

import '../constants/app_elevation.dart';
import '../constants/app_palette.dart';
import '../constants/app_radius.dart';
import '../constants/app_spacing.dart';
import '../extensions/build_context_extensions.dart';

/// The base surface used across Islamic World.
///
/// A soft, generously rounded container with a hairline border and an optional
/// diffuse shadow (light theme only). All cards in the app should be built from
/// this widget so surfaces stay visually identical everywhere.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.gradient,
    this.borderRadius,
  });

  final Widget child;

  /// Inner padding. Defaults to [AppSpacing.lg] on all sides.
  final EdgeInsetsGeometry? padding;

  /// When provided, the card becomes tappable with a Material ripple.
  final VoidCallback? onTap;

  /// Optional gradient fill (replaces the solid surface colour).
  final Gradient? gradient;

  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final BorderRadius radius = borderRadius ?? AppRadius.borderLg;

    final Widget content = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: child,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? palette.surface : null,
        gradient: gradient,
        borderRadius: radius,
        border: Border.all(
          color: palette.divider.withAlpha(context.isDarkMode ? 120 : 180),
        ),
        boxShadow: context.isDarkMode ? null : AppElevation.soft(palette.shadow),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: content,
              ),
      ),
    );
  }
}
