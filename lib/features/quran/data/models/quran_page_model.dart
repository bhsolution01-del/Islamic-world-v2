import 'package:flutter/foundation.dart';

import '../../domain/models/quran_page_key.dart';
import 'quran_page_json_model.dart';

/// A fully loaded Mushaf page: its raw SVG plus its decoded JSON layout.
///
/// Instances only ever come from a [QuranRepository] so the riwayah is always
/// explicit, the page number is always validated, and no code path can mix up
/// transmissions. Nothing here renders anything — Part 2B owns rendering.
@immutable
class QuranPage {
  const QuranPage({
    required this.key,
    required this.svgContent,
    required this.layout,
    this.svgByteLength,
  });

  final QuranPageKey key;

  /// The page's `NNN.svg` file content as UTF-8 text, byte-identical to disk.
  final String svgContent;

  /// The decoded `NNN.json` layout for the same page.
  final QuranPageLayout layout;

  /// Raw byte length of the SVG file when known (diagnostics, LRU accounting).
  final int? svgByteLength;
}
