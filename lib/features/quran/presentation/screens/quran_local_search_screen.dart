import 'package:flutter/material.dart';
import '../../../../core/constants/app_palette.dart';
import '../../../../core/constants/app_radius.dart';
import '../../../../core/services/service_locator.dart';
import '../../domain/models/quran_riwayah.dart';
import '../../domain/models/quran_page_key.dart';
import '../../domain/quran_errors.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../data/models/quran_surah_model.dart';
import '../../domain/repositories/quran_repository.dart';

/// Search result item for local Quran search.
@immutable
class QuranSearchResult {
  const QuranSearchResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.pageNumber,
    this.surahNumber,
    this.ayahNumber,
  });

  final QuranSearchResultType type;
  final String title;
  final String subtitle;
  final int pageNumber;
  final int? surahNumber;
  final int? ayahNumber;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranSearchResult &&
            other.type == type &&
            other.title == title &&
            other.pageNumber == pageNumber);
  }

  @override
  int get hashCode => Object.hash(type, title, pageNumber);
}

enum QuranSearchResultType {
  surah,
  ayah,
  page,
}

/// Local Quran search screen.
///
/// Searches surah metadata (name, number) and returns results that
/// navigate to the correct Mushaf page. Does NOT search ayah text
/// unless reliable local ayah text is available in the dataset.
class QuranLocalSearchScreen extends StatefulWidget {
  const QuranLocalSearchScreen({
    super.key,
    required this.riwayah,
    required this.onResultSelected,
    this.repository,
  });

  final QuranRiwayah riwayah;
  final ValueChanged<QuranSearchResult> onResultSelected;
  final QuranRepository? repository;

  @override
  State<QuranLocalSearchScreen> createState() => _QuranLocalSearchScreenState();
}

class _QuranLocalSearchScreenState extends State<QuranLocalSearchScreen> {
  List<QuranSurahMetadata> _surahs = <QuranSurahMetadata>[];
  List<QuranSearchResult> _results = <QuranSearchResult>[];
  bool _loading = true;
  bool _hasSearched = false;
  String _query = '';

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _loadSurahs();
    _searchController.addListener(_onSearchChanged);
    _searchFocus.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadSurahs() async {
    try {
      final QuranRepository? repository = widget.repository ??
          (() {
            try {
              return ServiceLocator.instance.get<QuranRepository>();
            } catch (_) {
              return null;
            }
          }());

      if (repository == null) {
        throw const UnsupportedQuranSourceException('No QuranRepository available');
      }

      final List<QuranSurahMetadata> surahs = await repository.getSurahMetadata(widget.riwayah);
      if (!mounted) return;
      setState(() {
        _surahs = surahs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  void _onSearchChanged() {
    final String query = _searchController.text.trim();
    setState(() {
      _query = query;
      _hasSearched = true;
      _results = _performSearch(query);
    });
  }

  List<QuranSearchResult> _performSearch(String query) {
    if (query.isEmpty) return <QuranSearchResult>[];

    final String lowerQuery = query.toLowerCase();
    final List<QuranSearchResult> results = <QuranSearchResult>[];

    // Search surahs by number, Arabic name, English name, translation
    for (final QuranSurahMetadata surah in _surahs) {
      final String num = surah.number.toString();
      final String nameAr = surah.nameArabic;
      final String nameEn = surah.nameEnglish.toLowerCase();
      final String trans = surah.nameTranslation.toLowerCase();

      if (num.contains(query) ||
          nameAr.contains(query) ||
          nameEn.contains(lowerQuery) ||
          trans.contains(lowerQuery)) {
        results.add(QuranSearchResult(
          type: QuranSearchResultType.surah,
          title: '${surah.nameArabic} (${surah.nameEnglish})',
          subtitle: 'Surah ${surah.number} · ${surah.ayahCount} ayahs · Page ${surah.startPageNumber}',
          pageNumber: surah.startPageNumber,
          surahNumber: surah.number,
        ));
      }
    }

    // Search by page number directly
    final int? pageNum = int.tryParse(query);
    if (pageNum != null && QuranPageNumbers.isValid(pageNum)) {
      results.insert(0, QuranSearchResult(
        type: QuranSearchResultType.page,
        title: 'Page $pageNum',
        subtitle: 'Navigate directly to page $pageNum',
        pageNumber: pageNum,
      ));
    }

    // Search by surah:ayah reference (e.g., "2:255")
    if (query.contains(':') || query.contains(':')) {
      final List<String> parts = query.split(RegExp(r'[:：]'));
      if (parts.length == 2) {
        final int? surahNum = int.tryParse(parts[0].trim());
        final int? ayahNum = int.tryParse(parts[1].trim());
        if (surahNum != null && ayahNum != null && surahNum >= 1 && surahNum <= 114) {
          // Find the surah
          final QuranSurahMetadata? surah = _surahs
              .where((s) => s.number == surahNum)
              .firstOrNull;
          if (surah != null && ayahNum <= surah.ayahCount) {
            results.add(QuranSearchResult(
              type: QuranSearchResultType.ayah,
              title: 'Ayah $surahNum:$ayahNum',
              subtitle: '${surah.nameArabic} · Page ${surah.startPageNumber}',
              pageNumber: surah.startPageNumber,
              surahNumber: surahNum,
              ayahNumber: ayahNum,
            ));
          }
        }
      }
    }

    // Remove duplicates by pageNumber
    final Set<int> seenPages = <int>{};
    return results.where((r) => seenPages.add(r.pageNumber)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: 'Search'),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Search bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _searchController,
                focusNode: _searchFocus,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search surah, ayah (2:255), or page...',
                  prefixIcon: Icon(Icons.search, color: palette.textMuted),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: palette.textMuted),
                          onPressed: () {
                            _searchController.clear();
                            _searchFocus.requestFocus();
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: palette.surfaceVariant,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.borderMd,
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
                style: textTheme.bodyLarge?.copyWith(color: palette.textPrimary),
                textInputAction: TextInputAction.search,
              ),
            ),

            // Results
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2.4))
                  : !_hasSearched
                      ? _EmptySearchView()
                      : _results.isEmpty
                          ? _NoResultsView(query: _query)
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                              itemCount: _results.length,
                              separatorBuilder: (_, __) => Divider(height: 1, color: palette.divider),
                              itemBuilder: (context, index) {
                                final QuranSearchResult result = _results[index];
                                return _SearchResultTile(
                                  result: result,
                                  onTap: () {
                                    widget.onResultSelected(result);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchResultTile extends StatelessWidget {
  const _SearchResultTile({
    required this.result,
    required this.onTap,
  });

  final QuranSearchResult result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    IconData leadingIcon;
    Color leadingColor;

    switch (result.type) {
      case QuranSearchResultType.surah:
        leadingIcon = Icons.menu_book;
        leadingColor = palette.primary;
        break;
      case QuranSearchResultType.ayah:
        leadingIcon = Icons.format_align_justify;
        leadingColor = palette.secondary;
        break;
      case QuranSearchResultType.page:
        leadingIcon = Icons.description;
        leadingColor = palette.textMuted;
        break;
    }

    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: leadingColor.withAlpha(26),
        child: Icon(leadingIcon, color: leadingColor, size: AppSizes.iconMd),
      ),
      title: Text(
        result.title,
        style: textTheme.titleMedium?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        result.subtitle,
        style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
      ),
      trailing: Icon(Icons.chevron_right, color: palette.textMuted),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
    );
  }
}

class _EmptySearchView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.search, size: 64, color: palette.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Search the Quran',
              style: textTheme.titleMedium?.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Type a surah name, number, ayah reference (2:255), or page number.',
              style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResultsView extends StatelessWidget {
  const _NoResultsView({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(Icons.search_off, size: 64, color: palette.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No results for "$query"',
              style: textTheme.titleMedium?.copyWith(color: palette.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Try a surah name (Al-Baqarah), number (2), ayah reference (2:255), or page (300).',
              style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}