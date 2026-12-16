import 'package:flutter/widgets.dart';

/// Elevation and shadow tokens for Islamic World.
///
/// Elevation is expressed as Material elevation values *and* as ready-made soft
/// shadows, because the design system favours diffuse shadows over Material's
/// default tight ones.
abstract final class AppElevation {
  /// Flat - no shadow.
  static const double none = 0;

  /// Slightly raised surfaces (list cards).
  static const double low = 1;

  /// Default raised surface (cards).
  static const double medium = 2;

  /// Prominent surface (hero cards, floating elements).
  static const double high = 4;

  /// Overlays (dialogs, sheets).
  static const double overlay = 8;

  /// Soft, diffuse shadow for cards.
  static List<BoxShadow> soft(Color shadowColor) => <BoxShadow>[
        BoxShadow(
          color: shadowColor,
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ];

  /// Stronger shadow for hero surfaces.
  static List<BoxShadow> raised(Color shadowColor) => <BoxShadow>[
        BoxShadow(
          color: shadowColor,
          blurRadius: 32,
          offset: const Offset(0, 12),
        ),
      ];
}
