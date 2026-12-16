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

/// Screen for navigating to a specific Surah.
///
/// Loads surah metadata from the repository and displays a searchable list.
/// Tapping a surah navigates to its starting page in the Quran reader.
class QuranSurahNavigationScreen extends StatefulWidget {
  const QuranSurahNavigationScreen({
    super.key,
    required this.riwayah,
    required this.onSurahSelected,
    this.repository,
  });

  final QuranRiwayah riwayah;
  final ValueChanged<int> onSurahSelected; // page number to navigate to
  final QuranRepository? repository;

  @override
  State<QuranSurahNavigationScreen> createState() => _QuranSurahNavigationScreenState();
}

class _QuranSurahNavigationScreenState extends State<QuranSurahNavigationScreen> {
  List<QuranSurahMetadata> _surahs = <QuranSurahMetadata>[];
  List<QuranSurahMetadata> _filteredSurahs = <QuranSurahMetadata>[];
  bool _loading = true;
  String _query = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSurahs();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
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
        _filteredSurahs = surahs;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      // Error handling could show a snackbar or error state
    }
  }

  void _onSearchChanged() {
    final String query = _searchController.text.toLowerCase().trim();
    setState(() {
      _query = query;
      if (query.isEmpty) {
        _filteredSurahs = _surahs;
      } else {
        _filteredSurahs = _surahs.where((s) {
          final String num = s.number.toString();
          final String nameAr = s.nameArabic.toLowerCase();
          final String nameEn = s.nameEnglish.toLowerCase();
          final String trans = s.nameTranslation.toLowerCase();
          return num.contains(query) ||
              nameAr.contains(query) ||
              nameEn.contains(query) ||
              trans.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: 'Surahs'),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Search bar
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search surahs...',
                  prefixIcon: Icon(Icons.search, color: palette.textMuted),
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
              ),
            ),

            // Surah list
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(strokeWidth: 2.4))
                  : _filteredSurahs.isEmpty
                      ? Center(
                          child: Text(
                            _query.isEmpty ? 'No surahs found' : 'No matches for "$_query"',
                            style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          itemCount: _filteredSurahs.length,
                          separatorBuilder: (_, __) => Divider(height: 1, color: palette.divider),
                          itemBuilder: (context, index) {
                            final QuranSurahMetadata surah = _filteredSurahs[index];
                            return _SurahTile(
                              surah: surah,
                              onTap: () {
                                widget.onSurahSelected(surah.startPageNumber);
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

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.surah,
    required this.onTap,
  });

  final QuranSurahMetadata surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: palette.primaryContainer,
        child: Text(
          surah.number.toString(),
          style: textTheme.titleMedium?.copyWith(
            color: palette.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        surah.nameArabic,
        style: textTheme.titleMedium?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${surah.nameEnglish} — ${surah.nameTranslation}',
            style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Row(
            children: <Widget>[
              Icon(Icons.format_list_numbered, size: AppSizes.iconSm, color: palette.textMuted),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                '${surah.ayahCount} ayahs',
                style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(Icons.menu_book, size: AppSizes.iconSm, color: palette.textMuted),
              const SizedBox(width: AppSpacing.xxs),
              Text(
                'Page ${surah.startPageNumber}',
                style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
              ),
              if (surah.juzNumber != null) ...[
                const SizedBox(width: AppSpacing.sm),
                Icon(Icons.tag, size: AppSizes.iconSm, color: palette.secondary),
                const SizedBox(width: AppSpacing.xxs),
                Text(
                  'Juz ${surah.juzNumber}',
                  style: textTheme.bodySmall?.copyWith(
                    color: palette.secondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
    );
  }
}