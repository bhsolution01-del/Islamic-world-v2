import 'package:flutter/foundation.dart';

import '../models/quran_ayah_reference.dart';
import '../models/quran_riwayah.dart';

/// The playback state of the Quran audio player.
enum QuranAudioPlayerState {
  /// No audio loaded or ready to load.
  idle,

  /// Loading audio source.
  loading,

  /// Audio is playing.
  playing,

  /// Audio is paused.
  paused,

  /// Audio completed naturally.
  completed,

  /// An error occurred.
  error,
}

/// Configuration for a single ayah playback request.
@immutable
class QuranAyahPlayRequest {
  const QuranAyahPlayRequest({
    required this.ayahReference,
    this.repeatCount = 1,
    this.continuous = false,
  });

  final QuranAyahReference ayahReference;
  final int repeatCount; // 1..10, or -1 for infinite
  final bool continuous; // if true, play subsequent ayahs after this one

  bool get isInfiniteRepeat => repeatCount < 0;

  int get effectiveRepeatCount => isInfiniteRepeat ? -1 : repeatCount.clamp(1, 10);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranAyahPlayRequest &&
            other.ayahReference == ayahReference &&
            other.repeatCount == repeatCount &&
            other.continuous == continuous);
  }

  @override
  int get hashCode => Object.hash(ayahReference, repeatCount, continuous);
}

/// Current playback progress and metadata.
@immutable
class QuranAudioProgress {
  const QuranAudioProgress({
    required this.currentAyah,
    required this.position,
    required this.duration,
    required this.repeatIndex,
    required this.totalRepeats,
  });

  /// The ayah currently playing.
  final QuranAyahReference currentAyah;

  /// Current playback position within the current ayah.
  final Duration position;

  /// Total duration of the current ayah.
  final Duration duration;

  /// Zero-based index of the current repeat (0 = first play).
  final int repeatIndex;

  /// Total repeats configured (-1 for infinite).
  final int totalRepeats;

  double get progressFraction =>
      duration.inMilliseconds > 0 ? position.inMilliseconds / duration.inMilliseconds : 0.0;

  bool get isInfiniteRepeat => totalRepeats < 0;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranAudioProgress &&
            other.currentAyah == currentAyah &&
            other.position == position &&
            other.duration == duration &&
            other.repeatIndex == repeatIndex &&
            other.totalRepeats == totalRepeats);
  }

  @override
  int get hashCode =>
      Object.hash(currentAyah, position, duration, repeatIndex, totalRepeats);
}

/// Error information for audio playback failures.
@immutable
class QuranAudioError {
  const QuranAudioError({
    required this.message,
    this.ayahReference,
    this.isSourceUnavailable = false,
  });

  final String message;
  final QuranAyahReference? ayahReference;
  final bool isSourceUnavailable;

  @override
  String toString() => 'QuranAudioError: $message${ayahReference != null ? ' (${ayahReference})' : ''}';
}

/// Interface for Quran audio playback.
///
/// The implementation is platform-specific (Android MediaPlayer, iOS AVPlayer,
/// or a Dart package like just_audio). This abstraction keeps the domain
/// testable and decoupled from any specific audio engine.
abstract interface class QuranAudioPlayer {
  /// Current playback state.
  QuranAudioPlayerState get state;

  /// Stream of state changes.
  Stream<QuranAudioPlayerState> get stateStream;

  /// Stream of playback progress updates (emitted periodically during playback).
  Stream<QuranAudioProgress> get progressStream;

  /// Stream of errors.
  Stream<QuranAudioError> get errorStream;

  /// Loads and prepares an ayah for playback.
  ///
  /// Returns true if the audio source was found and loaded successfully.
  /// Returns false if the audio source is unavailable (not an error — just
  /// not present on device yet).
  Future<bool> load(QuranAyahPlayRequest request);

  /// Starts or resumes playback.
  Future<void> play();

  /// Pauses playback.
  Future<void> pause();

  /// Stops playback and resets to idle.
  Future<void> stop();

  /// Seeks to a position within the current ayah.
  Future<void> seek(Duration position);

  /// Skips to the next ayah (if continuous mode and next ayah exists).
  Future<void> nextAyah();

  /// Skips to the previous ayah (if continuous mode and previous ayah exists).
  Future<void> previousAyah();

  /// Releases all resources.
  Future<void> dispose();

  /// Whether audio source is available for the given ayah.
  ///
  /// Used by UI to show/hide playback controls honestly.
  Future<bool> isSourceAvailable(QuranAyahReference ayahReference);
}

/// A "no-op" audio player used when no audio files are available.
///
/// All operations succeed but do nothing. State stays [idle]. This allows
/// the UI to be built and tested without requiring actual audio assets.
class QuranAudioPlayerUnavailable implements QuranAudioPlayer {
  @override
  QuranAudioPlayerState get state => QuranAudioPlayerState.idle;

  @override
  Stream<QuranAudioPlayerState> get stateStream =>
      Stream.value(QuranAudioPlayerState.idle);

  @override
  Stream<QuranAudioProgress> get progressStream => const Stream.empty();

  @override
  Stream<QuranAudioError> get errorStream => const Stream.empty();

  @override
  Future<bool> load(QuranAyahPlayRequest request) async => false;

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> nextAyah() async {}

  @override
  Future<void> previousAyah() async {}

  @override
  Future<void> dispose() async {}

  @override
  Future<bool> isSourceAvailable(QuranAyahReference ayahReference) async => false;
}