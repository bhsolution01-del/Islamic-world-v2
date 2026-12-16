import 'package:flutter/material.dart';
import '../../../core/constants/app_palette.dart';
import '../../../core/constants/app_radius.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/extensions/build_context_extensions.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/storage/app_storage.dart';
import '../../../core/widgets/app_top_bar.dart';
import '../../../core/widgets/secondary_button.dart';
import '../data/storage/quran_reading_position_storage.dart';
import '../domain/models/quran_page_key.dart';
import '../domain/models/quran_reading_position.dart';
import '../domain/models/quran_riwayah.dart';
import 'rendering/quran_render_config.dart';
import 'widgets/quran_svg_page.dart';

/// The production Quran Mushaf reader.
///
/// Displays real KFQC SVG pages through [QuranSvgPage] inside a horizontally
/// paging [PageView]. All state (riwayah, current page, reading position) is
/// managed locally; persistence uses the existing [AppStorage] seam.
class QuranReaderScreen extends StatefulWidget {
  const QuranReaderScreen({super.key});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  static const int _totalPages = QuranPageNumbers.last;

  late final PageController _pageController;
  late final QuranReadingPositionStorage _positionStorage;

  QuranRiwayah _riwayah = QuranRiwayah.hafs;
  int _currentPage = 1;

  bool _restored = false;
  bool _restoring = true;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _positionStorage = QuranReadingPositionStorage(
      ServiceLocator.instance.get<AppStorage>(),
    );
    _restorePosition();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _restorePosition() async {
    final QuranReadingPosition position = await _positionStorage.read();
    if (!mounted) return;

    setState(() {
      _riwayah = position.riwayah;
      _currentPage = position.pageNumber;
      _restored = true;
      _restoring = false;
    });

    // Jump to the restored page after the first frame so PageView is ready.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(_currentPage - 1);
      }
    });
  }

  Future<void> _savePosition() async {
    await _positionStorage.write(
      QuranReadingPosition(riwayah: _riwayah, pageNumber: _currentPage),
    );
  }

  void _onPageChanged(int index) {
    final int page = index + 1;
    if (page != _currentPage && mounted) {
      setState(() => _currentPage = page);
      _savePosition();
    }
  }

  void _goToPage(int page) {
    if (!QuranPageNumbers.isValid(page)) return;
    if (!mounted) return;
    if (!_pageController.hasClients) return;

    setState(() => _currentPage = page);
    _pageController.animateToPage(
      page - 1,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
    _savePosition();
  }

  void _previousPage() {
    if (_currentPage > QuranPageNumbers.first) {
      _goToPage(_currentPage - 1);
    }
  }

  void _nextPage() {
    if (_currentPage < QuranPageNumbers.last) {
      _goToPage(_currentPage + 1);
    }
  }

  void _showRiwayahSelector() {
    showModalBottomSheet<QuranRiwayah>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (BuildContext context) {
        return _RiwayahSelectorSheet(
          currentRiwayah: _riwayah,
          onSelected: (QuranRiwayah riwayah) {
            Navigator.pop(context);
            if (riwayah != _riwayah) {
              setState(() {
                _riwayah = riwayah;
                // Page number is preserved since both riwayahs have 604 pages.
                _pageController.jumpToPage(_currentPage - 1);
              });
              _savePosition();
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    if (_restoring) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2.4)),
      );
    }

    return Scaffold(
      appBar: _ReaderAppBar(
        riwayah: _riwayah,
        currentPage: _currentPage,
        totalPages: _totalPages,
        onRiwayahTap: _showRiwayahSelector,
        onBack: () => Navigator.maybePop(context),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _totalPages,
                onPageChanged: _onPageChanged,
                itemBuilder: (BuildContext context, int index) {
                  final int pageNumber = index + 1;
                  return QuranSvgPage(
                    key: ValueKey<String>('${_riwayah.name}-$pageNumber'),
                    riwayah: _riwayah,
                    pageNumber: pageNumber,
                    config: const QuranRenderConfig(),
                  );
                },
              ),
            ),
            _ReaderBottomControls(
              currentPage: _currentPage,
              totalPages: _totalPages,
              onPrevious: _previousPage,
              onNext: _nextPage,
            ),
          ],
        ),
      ),
    );
  }
}

/// Top app bar for the Quran reader.
class _ReaderAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ReaderAppBar({
    required this.riwayah,
    required this.currentPage,
    required this.totalPages,
    required this.onRiwayahTap,
    required this.onBack,
  });

  final QuranRiwayah riwayah;
  final int currentPage;
  final int totalPages;
  final VoidCallback onRiwayahTap;
  final VoidCallback onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return AppBar(
      title: Text(
        '$currentPage / $totalPages',
        style: textTheme.titleMedium?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      titleTextStyle: textTheme.titleLarge,
      backgroundColor: palette.background,
      surfaceTintColor: Colors.transparent,
      foregroundColor: palette.textPrimary,
      iconTheme: IconThemeData(color: palette.textPrimary),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBack,
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      ),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.menu_book),
          onPressed: onRiwayahTap,
          tooltip: 'Select Riwayah',
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }
}

/// Bottom controls: Previous / Page indicator / Next.
class _ReaderBottomControls extends StatelessWidget {
  const _ReaderBottomControls({
    required this.currentPage,
    required this.totalPages,
    required this.onPrevious,
    required this.onNext,
  });

  final int currentPage;
  final int totalPages;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final bool canGoPrevious = currentPage > QuranPageNumbers.first;
    final bool canGoNext = currentPage < QuranPageNumbers.last;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(
            top: BorderSide(color: palette.divider, width: 0.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            SecondaryButton(
              icon: Icons.chevron_left,
              label: 'Previous',
              onPressed: canGoPrevious ? onPrevious : null,
            ),
            Text(
              '$currentPage / $totalPages',
              style: context.textTheme.bodyMedium?.copyWith(
                color: palette.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
            SecondaryButton(
              icon: Icons.chevron_right,
              label: 'Next',
              onPressed: canGoNext ? onNext : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// Modal bottom sheet for selecting the riwayah.
class _RiwayahSelectorSheet extends StatelessWidget {
  const _RiwayahSelectorSheet({
    required this.currentRiwayah,
    required this.onSelected,
  });

  final QuranRiwayah currentRiwayah;
  final ValueChanged<QuranRiwayah> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Riwayah',
            style: textTheme.titleMedium?.copyWith(
              color: palette.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (final QuranRiwayah riwayah in QuranRiwayah.values)
            ListTile(
              title: Text(
                riwayah.displayName,
                style: textTheme.bodyLarge?.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              trailing: riwayah == currentRiwayah
                  ? Icon(Icons.check, color: palette.primary)
                  : null,
              onTap: () => onSelected(riwayah),
              contentPadding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.borderMd,
              ),
            ),
        ],
      ),
    );
  }
}