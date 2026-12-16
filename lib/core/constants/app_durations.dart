/// Animation and transition durations used across Islamic World.
///
/// Motion is deliberately calm - the app should feel composed, never bouncy.
abstract final class AppDurations {
  /// Fast micro-interactions (icon transitions, taps).
  static const Duration fast = Duration(milliseconds: 150);

  /// Default transition duration.
  static const Duration medium = Duration(milliseconds: 250);

  /// Slower, more deliberate transitions (screen fades, sheets).
  static const Duration slow = Duration(milliseconds: 400);

  /// Brand reveal on the splash screen.
  static const Duration splash = Duration(milliseconds: 700);
}
