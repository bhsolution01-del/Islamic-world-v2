import 'package:flutter/material.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../domain/models/quran_riwayah.dart';
import '../widgets/quran_svg_page.dart';

/// **Development / test surface only.**
///
/// A minimal harness for verifying that the KFQC SVG renderer displays real
/// pages from the canonical dataset for both transmissions. It is deliberately
/// small: riwayah switch, three representative pages, and the renderer.
///
/// This is **not** the Quran reader — there is no page navigation, no swipe, no
/// zoom, no ayah interaction and no settings. It is reachable only through the
/// debug-only `/dev/quran-render` route, which falls through to the unknown
/// route screen in release builds.
///
/// Labels are developer-facing English and intentionally not localised.
class QuranRenderLabScreen extends StatefulWidget {
  const QuranRenderLabScreen({super.key});

  /// Representative pages: the start of the Mushaf, a dense middle page and the
  /// final page.
  static const List<int> samplePages = <int>[1, 300, 604];

  @override
  State<QuranRenderLabScreen> createState() => _QuranRenderLabScreenState();
}

class _QuranRenderLabScreenState extends State<QuranRenderLabScreen> {
  QuranRiwayah _riwayah = QuranRiwayah.hafs;
  int _pageNumber = QuranRenderLabScreen.samplePages.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(title: 'Quran Render Lab (dev)'),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Development surface — verifies KFQC SVG rendering. '
                      'Not the Quran reader.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SegmentedButton<QuranRiwayah>(
                      segments: const <ButtonSegment<QuranRiwayah>>[
                        ButtonSegment<QuranRiwayah>(
                          value: QuranRiwayah.hafs,
                          label: Text('Hafs'),
                        ),
                        ButtonSegment<QuranRiwayah>(
                          value: QuranRiwayah.warsh,
                          label: Text('Warsh'),
                        ),
                      ],
                      selected: <QuranRiwayah>{_riwayah},
                      onSelectionChanged: (Set<QuranRiwayah> next) =>
                          setState(() => _riwayah = next.first),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<int>(
                      segments: const <ButtonSegment<int>>[
                        ButtonSegment<int>(value: 1, label: Text('001')),
                        ButtonSegment<int>(value: 300, label: Text('300')),
                        ButtonSegment<int>(value: 604, label: Text('604')),
                      ],
                      selected: <int>{_pageNumber},
                      onSelectionChanged: (Set<int> next) =>
                          setState(() => _pageNumber = next.first),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${_riwayah.displayName} · page $_pageNumber · '
                      'via QuranRepository',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: QuranSvgPage(
                  key: ValueKey<String>('$_riwayah-$_pageNumber'),
                  riwayah: _riwayah,
                  pageNumber: _pageNumber,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
