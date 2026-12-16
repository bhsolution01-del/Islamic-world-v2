import 'package:flutter/widgets.dart';

/// Width classes used to adapt the layout across phones.
///
/// The product targets phones only (Android and iOS), so three compact bands are
/// enough; wide desktop layouts are intentionally out of scope.
enum ScreenSize {
  /// Small phones (e.g. 320-360 dp wide).
  compact,

  /// Standard phones (360-430 dp wide).
  medium,

  /// Large phones / small tablets in portrait (>= 430 dp wide).
  expanded,
}

/// Breakpoints (in logical pixels) separating the [ScreenSize] bands.
abstract final class AppBreakpoints {
  static const double compact = 360;
  static const double expanded = 430;
}

extension ScreenSizeX on BuildContext {
  /// Current [ScreenSize] derived from the shortest side of the window.
  ScreenSize get screenSize {
    final double width = MediaQuery.sizeOf(this).width;
    if (width < AppBreakpoints.compact) {
      return ScreenSize.compact;
    }
    if (width < AppBreakpoints.expanded) {
      return ScreenSize.medium;
    }
    return ScreenSize.expanded;
  }

  bool get isCompactWidth => screenSize == ScreenSize.compact;

  /// Horizontal padding that adapts to the available width.
  double get horizontalPadding {
    switch (screenSize) {
      case ScreenSize.compact:
        return 16;
      case ScreenSize.medium:
        return 20;
      case ScreenSize.expanded:
        return 24;
    }
  }
}
