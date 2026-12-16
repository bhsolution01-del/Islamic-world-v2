import 'package:flutter/foundation.dart';

/// Controls the repeat behavior for ayah playback.
///
/// Supports repeat counts: 1×, 2×, 3×, 5×, 10×, ∞
/// The controller is stateless and testable — it doesn't manage audio,
/// only the repeat logic.
@immutable
class QuranRepeatController {
  const QuranRepeatController(this.repeatCount);

  /// The configured repeat count.
  ///
  /// - 1..10: finite repeats
  /// - -1: infinite repeat
  final int repeatCount;

  /// Creates a controller for the given repeat option.
  factory QuranRepeatController.fromOption(RepeatOption option) {
    return QuranRepeatController(option.value);
  }

  /// Whether this is an infinite repeat.
  bool get isInfinite => repeatCount < 0;

  /// The effective repeat count (1..10, or -1 for infinite).
  int get effectiveCount => repeatCount;

  /// Returns the next repeat index after [currentIndex], or null if done.
  ///
  /// [currentIndex] is zero-based (0 = first play).
  int? nextRepeatIndex(int currentIndex) {
    if (isInfinite) {
      return currentIndex + 1;
    }
    if (currentIndex + 1 < repeatCount) {
      return currentIndex + 1;
    }
    return null;
  }

  /// Whether there are more repeats after [currentIndex].
  bool hasMoreRepeats(int currentIndex) {
    return nextRepeatIndex(currentIndex) != null;
  }

  /// Total plays that will occur (or -1 for infinite).
  int get totalPlays => isInfinite ? -1 : repeatCount;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranRepeatController && other.repeatCount == repeatCount);
  }

  @override
  int get hashCode => repeatCount.hashCode;

  @override
  String toString() => isInfinite ? '∞' : '${repeatCount}×';
}

/// Available repeat options for the UI.
enum RepeatOption {
  /// Play once.
  once(1),

  /// Play twice.
  twice(2),

  /// Play three times.
  thrice(3),

  /// Play five times.
  fiveTimes(5),

  /// Play ten times.
  tenTimes(10),

  /// Repeat infinitely until stopped.
  infinite(-1);

  const RepeatOption(this.value);

  /// The raw repeat count value (-1 for infinite, 1..10 for finite).
  final int value;

  /// Display label for the UI.
  String get label => this == infinite ? '∞' : '${value}×';

  /// All options in order for UI presentation.
  static const List<RepeatOption> all = [
    once,
    twice,
    thrice,
    fiveTimes,
    tenTimes,
    infinite,
  ];

  /// Creates a controller from this option.
  QuranRepeatController toController() => QuranRepeatController.fromOption(this);
}