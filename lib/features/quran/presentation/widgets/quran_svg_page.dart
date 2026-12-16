import 'package:flutter/material.dart';

import '../../../../core/services/service_locator.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/models/quran_riwayah.dart';
import '../../domain/quran_errors.dart';
import '../../domain/repositories/quran_repository.dart';
import '../rendering/quran_render_config.dart';
import '../rendering/quran_svg_renderer.dart';
import '../rendering/quran_svg_view_box.dart';

/// Renders one KFQC Mushaf page from the canonical local dataset.
///
/// Give it a riwayah and a page number: it validates the number, resolves a
/// [QuranRepository] (injected, otherwise from the [ServiceLocator]), reads the
/// page SVG through it and hands the result to [QuranSvgRenderer]. The widget
/// never builds a file path itself.
///
/// States: **loading** ([LoadingState]) while the page is read, **loaded** for
/// the proportional paper-backed page, and **error** ([ErrorState]) carrying a
/// developer-friendly message plus Retry.
///
/// Failure handling is strict: an unreadable Hafs page surfaces an error and
/// **never** falls back to Warsh (or vice versa), and no substitute content is
/// ever shown.
class QuranSvgPage extends StatefulWidget {
  const QuranSvgPage({
    super.key,
    required this.riwayah,
    required this.pageNumber,
    this.config = const QuranRenderConfig(),
    this.repository,
    this.semanticLabel,
  });

  final QuranRiwayah riwayah;
  final int pageNumber;
  final QuranRenderConfig config;

  /// Repository used for this instance. When null the shared repository is
  /// resolved from the [ServiceLocator]; when absent there too, an
  /// "unsupported source" error is shown rather than a fabricated page.
  final QuranRepository? repository;

  /// Accessible name for the page. Defaults to `"<Riwayah> page <n>"`.
  final String? semanticLabel;

  @override
  State<QuranSvgPage> createState() => _QuranSvgPageState();
}

class _QuranSvgPageState extends State<QuranSvgPage> {
  /// Monotonic counter so an in-flight load can never overwrite a newer one —
  /// this is what keeps Hafs and Warsh results isolated under fast switching.
  int _generation = 0;

  bool _loading = true;
  String? _svgSource;
  QuranSvgViewBox? _viewBox;
  Object? _error;

  void _reset() {
    _loading = true;
    _svgSource = null;
    _viewBox = null;
    _error = null;
  }

  @override
  void initState() {
    super.initState();
    _reset();
    _load();
  }

  @override
  void didUpdateWidget(covariant QuranSvgPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final bool keyChanged = oldWidget.riwayah != widget.riwayah ||
        oldWidget.pageNumber != widget.pageNumber;
    if (keyChanged || !identical(oldWidget.repository, widget.repository)) {
      // Mutated directly: this runs immediately before the fresh build, so the
      // outgoing page never renders under the incoming page's identity.
      _reset();
      _load();
    }
  }

  QuranRepository? _resolveRepository() {
    if (widget.repository != null) {
      return widget.repository;
    }
    final ServiceLocator locator = ServiceLocator.instance;
    if (locator.isRegistered<QuranRepository>()) {
      return locator.get<QuranRepository>();
    }
    return null;
  }

  Future<void> _load() async {
    final int generation = ++_generation;
    // Yield once so every setState below lands *after* the current build phase.
    // initState and didUpdateWidget both run inside it, and a synchronous
    // failure (bad page number, missing repository) would otherwise notify
    // during the build.
    await Future<void>.value();
    if (!mounted || generation != _generation) {
      return;
    }

    if (!QuranPageNumbers.isValid(widget.pageNumber)) {
      _settle(generation, error: InvalidPageNumberException(widget.pageNumber));
      return;
    }

    final QuranRepository? repository = _resolveRepository();
    if (repository == null) {
      _settle(
        generation,
        error: const UnsupportedQuranSourceException(
          'QuranSvgPage has no QuranRepository and none is registered',
        ),
      );
      return;
    }

    try {
      final String svg =
          await repository.getPageSvg(widget.riwayah, widget.pageNumber);
      final QuranSvgViewBox? parsed = QuranSvgViewBox.tryParse(svg);
      if (parsed == null) {
        _settle(
          generation,
          error: MalformedQuranDataException(
            what: 'page SVG viewBox',
            path: '${widget.riwayah.rootDirectoryName}/svg/'
                '${widget.pageNumber.toString().padLeft(3, '0')}.svg',
            cause: 'the root <svg> element has no usable viewBox attribute',
          ),
        );
        return;
      }
      _settle(generation, svg: svg, viewBox: parsed);
    } catch (error) {
      _settle(generation, error: error);
    }
  }

  void _settle(
    int generation, {
    String? svg,
    QuranSvgViewBox? viewBox,
    Object? error,
  }) {
    if (!mounted || generation != _generation) {
      return;
    }
    setState(() {
      _loading = false;
      _svgSource = svg;
      _viewBox = viewBox;
      _error = error;
    });
  }

  void _retry() {
    setState(_reset);
    _load();
  }

  String get _defaultLabel =>
      '${widget.riwayah.displayName} page ${widget.pageNumber}';

  String _errorText(Object error) {
    if (error is QuranException) {
      return error.message;
    }
    return 'Unable to render this page (${error.runtimeType}).';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const LoadingState();
    }

    final Object? error = _error;
    if (error != null) {
      return ErrorState(message: _errorText(error), onRetry: _retry);
    }

    final String? svg = _svgSource;
    final QuranSvgViewBox? viewBox = _viewBox;
    if (svg == null || viewBox == null) {
      return ErrorState(
        message: 'Page state was empty after loading.',
        onRetry: _retry,
      );
    }

    return QuranSvgRenderer(
      svgSource: svg,
      viewBox: viewBox,
      config: widget.config,
      semanticLabel: widget.semanticLabel ?? _defaultLabel,
    );
  }
}
