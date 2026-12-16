import 'package:flutter/foundation.dart';

import 'models/quran_riwayah.dart';

/// Base type for every Quran data-layer failure.
///
/// Callers can catch [QuranException] to handle all data problems uniformly,
/// or catch a subtype for a specific case. Messages are always developer
/// diagnostics carrying the riwayah/page/file that failed — the presentation
/// layer decides what the user sees.
@immutable
class QuranException implements Exception {
  const QuranException(this.message);

  final String message;

  @override
  String toString() => 'QuranException: $message';
}

/// A page number outside 1..604 was requested.
@immutable
class InvalidPageNumberException extends QuranException {
  const InvalidPageNumberException(this.pageNumber)
      : super(
          'Invalid page number $pageNumber; '
          'pages run from 1 to 604.',
        );

  final int pageNumber;
}

/// The riwayah token could not be mapped to a dataset.
@immutable
class InvalidRiwayahException extends QuranException {
  const InvalidRiwayahException(this.token)
      : super('Invalid riwayah token: "$token".');

  final String token;
}

/// A page SVG file is absent from the dataset.
@immutable
class PageSvgMissingException extends QuranException {
  const PageSvgMissingException({
    required this.riwayah,
    required this.pageNumber,
    required this.path,
  }) : super(
          'Missing page SVG for ${riwayah.displayName} page '
          '${pageNumber.toString().padLeft(3, '0')} at "$path".',
        );

  final QuranRiwayah riwayah;
  final int pageNumber;
  final String path;
}

/// A page JSON file is absent from the dataset.
@immutable
class PageJsonMissingException extends QuranException {
  const PageJsonMissingException({
    required this.riwayah,
    required this.pageNumber,
    required this.path,
  }) : super(
          'Missing page JSON for ${riwayah.displayName} page '
          '${pageNumber.toString().padLeft(3, '0')} at "$path".',
        );

  final QuranRiwayah riwayah;
  final int pageNumber;
  final String path;
}

/// A `surah.json` file is absent from the dataset.
@immutable
class SurahMetadataMissingException extends QuranException {
  const SurahMetadataMissingException({
    required this.riwayah,
    required this.path,
  }) : super(
          'Missing surah metadata for ${riwayah.displayName} at "$path".',
        );

  final QuranRiwayah riwayah;
  final String path;
}

/// A `markers.json` file is absent from the dataset.
@immutable
class MarkersMissingException extends QuranException {
  const MarkersMissingException({
    required this.riwayah,
    required this.path,
  }) : super(
          'Missing markers for ${riwayah.displayName} at "$path".',
        );

  final QuranRiwayah riwayah;
  final String path;
}

/// A file was found but its JSON could not be decoded into the expected shape.
@immutable
class MalformedQuranDataException extends QuranException {
  const MalformedQuranDataException({
    required this.what,
    required this.path,
    required this.cause,
  }) : super('Malformed $what at "$path": $cause.');

  final String what;
  final String path;
  final String cause;
}

/// A data-source implementation that this code does not know how to read from.
@immutable
class UnsupportedQuranSourceException extends QuranException {
  const UnsupportedQuranSourceException(String description)
      : super('Unsupported Quran source: $description.');
}
