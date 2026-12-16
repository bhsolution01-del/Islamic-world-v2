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

/// A Juz (part) entry for navigation.
@immutable
class QuranJuzEntry {
  const QuranJuzEntry({
    required this.number,
    required this.name,
    required this.startPageNumber,
    required this.startSurahNumber,
    required this.startAyahNumber,
  });

  final int number; // 1..30
  final String name; // e.g., "Juz 1: Alif Lam Mim"
  final int startPageNumber;
  final int startSurahNumber;
  final int startAyahNumber;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranJuzEntry && other.number == number);
  }

  @override
  int get hashCode => number.hashCode;
}

/// Screen for navigating by Juz (30 parts).
///
/// Derives Juz boundaries from surah metadata (juzNumber field).
/// If juzNumber is not available in the dataset, shows a notice.
class QuranJuzNavigationScreen extends StatefulWidget {
  const QuranJuzNavigationScreen({
    super.key,
    required this.riwayah,
    required this.onJuzSelected,
    this.repository,
  });

  final QuranRiwayah riwayah;
  final ValueChanged<int> onJuzSelected; // page number to navigate to
  final QuranRepository? repository;

  @override
  State<QuranJuzNavigationScreen> createState() => _QuranJuzNavigationScreenState();
}

class _QuranJuzNavigationScreenState extends State<QuranJuzNavigationScreen> {
  List<QuranJuzEntry> _juzList = <QuranJuzEntry>[];
  bool _loading = true;
  bool _juzDataUnavailable = false;

  @override
  void initState() {
    super.initState();
    _loadJuzData();
  }

  Future<void> _loadJuzData() async {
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

      // Build Juz entries from surah metadata
      final Map<int, QuranJuzEntry> juzMap = <int, QuranJuzEntry>{};
      for (final QuranSurahMetadata surah in surahs) {
        if (surah.juzNumber != null && surah.juzNumber! >= 1 && surah.juzNumber! <= 30) {
          final int juzNum = surah.juzNumber!;
          if (!juzMap.containsKey(juzNum) || surah.startPageNumber < juzMap[juzNum]!.startPageNumber) {
            juzMap[juzNum] = QuranJuzEntry(
              number: juzNum,
              name: 'Juz $juzNum',
              startPageNumber: surah.startPageNumber,
              startSurahNumber: surah.number,
              startAyahNumber: 1,
            );
          }
        }
      }

      final List<QuranJuzEntry> juzList = <QuranJuzEntry>[];
      for (int i = 1; i <= 30; i++) {
        if (juzMap.containsKey(i)) {
          juzList.add(juzMap[i]!);
        }
      }

      if (!mounted) return;
      setState(() {
        _juzList = juzList;
        _juzDataUnavailable = juzList.isEmpty;
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _juzDataUnavailable = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;
    final AppLocalizations l10n = context.l10n;

    return Scaffold(
      appBar: AppTopBar(title: 'Juz'),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2.4))
            : _juzDataUnavailable
                ? _UnavailableView(
                    message: 'Juz navigation data is not available in the current dataset.',
                    detail: 'The surah metadata does not contain juzNumber fields.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: _juzList.length,
                    separatorBuilder: (_, __) => Divider(height: 1, color: palette.divider),
                    itemBuilder: (context, index) {
                      final QuranJuzEntry juz = _juzList[index];
                      return _JuzTile(
                        juz: juz,
                        onTap: () {
                          widget.onJuzSelected(juz.startPageNumber);
                          Navigator.pop(context);
                        },
                      );
                    },
                  ),
      ),
    );
  }
}

class _JuzTile extends StatelessWidget {
  const _JuzTile({
    required this.juz,
    required this.onTap,
  });

  final QuranJuzEntry juz;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return ListTile(
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: palette.secondary.withAlpha(26),
        child: Text(
          juz.number.toString(),
          style: textTheme.titleLarge?.copyWith(
            color: palette.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      title: Text(
        'Juz ${juz.number}',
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
            'Starts at page ${juz.startPageNumber}',
            style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            'Surah ${juz.startSurahNumber}, Ayah ${juz.startAyahNumber}',
            style: textTheme.bodySmall?.copyWith(color: palette.textMuted),
          ),
        ],
      ),
      trailing: Icon(Icons.chevron_right, color: palette.textMuted),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
    );
  }
}

class _UnavailableView extends StatelessWidget {
  const _UnavailableView({
    required this.message,
    required this.detail,
  });

  final String message;
  final String detail;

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
            Icon(Icons.info_outline, size: 64, color: palette.textMuted),
            const SizedBox(height: AppSpacing.lg),
            Text(
              message,
              style: textTheme.titleMedium?.copyWith(color: palette.textPrimary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              detail,
              style: textTheme.bodyMedium?.copyWith(color: palette.textMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}