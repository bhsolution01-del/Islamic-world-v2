import 'package:flutter/material.dart';
import '../../../../core/constants/app_palette.dart';
import '../../../../core/constants/app_radius.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../domain/audio/quran_audio_player.dart';
import '../../domain/audio/quran_repeat_controller.dart';
import '../../domain/models/quran_ayah_reference.dart';
import '../../domain/models/quran_bookmark.dart';
import '../../domain/models/quran_riwayah.dart';
import '../widgets/quran_audio_mini_player.dart';

/// Bottom sheet with actions for a selected ayah.
///
/// Provides: Play, Repeat, Bookmark, Copy, Share
/// Shows audio player when audio is active.
class QuranAyahActionSheet extends StatefulWidget {
  const QuranAyahActionSheet({
    super.key,
    required this.ayahReference,
    required this.audioPlayer,
    required this.repeatController,
    required this.onPlay,
    required this.onBookmark,
    required this.onCopy,
    required this.onShare,
    this.onRepeatChanged,
    this.isBookmarked = false,
    this.onDismiss,
  });

  final QuranAyahReference ayahReference;
  final QuranAudioPlayer audioPlayer;
  final QuranRepeatController repeatController;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;
  final VoidCallback onCopy;
  final VoidCallback onShare;
  final ValueChanged<QuranRepeatController>? onRepeatChanged;
  final bool isBookmarked;
  final VoidCallback? onDismiss;

  @override
  State<QuranAyahActionSheet> createState() => _QuranAyahActionSheetState();
}

class _QuranAyahActionSheetState extends State<QuranAyahActionSheet> {
  late QuranRepeatController _repeatController;

  @override
  void initState() {
    super.initState();
    _repeatController = widget.repeatController;
  }

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;
    final AppLocalizations l10n = context.l10n;

    return DraggableScrollableSheet(
      initialChildSize: 0.45,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: AppRadius.borderXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Drag handle
              Container(
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header with ayah reference
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: <Widget>[
                    Text(
                      widget.ayahReference.shortReference,
                      style: textTheme.headlineSmall?.copyWith(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${widget.ayahReference.riwayah.displayName} · Page ${widget.ayahReference.pageNumber}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: palette.textMuted,
                      ),
                    ),
                    if (widget.ayahReference.isContinuationAyah) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: palette.warning.withAlpha(26),
                          borderRadius: AppRadius.borderPill,
                        ),
                        child: Text(
                          'Continuation ayah (spans pages)',
                          style: textTheme.labelSmall?.copyWith(
                            color: palette.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const Divider(height: 1),

              // Audio player (when playing)
              StreamBuilder<QuranAudioPlayerState>(
                stream: widget.audioPlayer.stateStream,
                initialData: widget.audioPlayer.state,
                builder: (context, snapshot) {
                  final QuranAudioPlayerState state = snapshot.data ?? QuranAudioPlayerState.idle;
                  if (state == QuranAudioPlayerState.idle) {
                    return const SizedBox.shrink();
                  }
                  return QuranAudioMiniPlayer(
                    player: widget.audioPlayer,
                    repeatController: _repeatController,
                    onDismiss: () => widget.audioPlayer.stop(),
                  );
                },
              ),

              // Actions list
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  children: <Widget>[
                    // Play / Pause
                    _ActionTile(
                      icon: Icons.play_arrow,
                      label: 'Play',
                      onTap: widget.onPlay,
                      iconColor: palette.primary,
                    ),

                    // Repeat selector
                    _RepeatSelectorTile(
                      repeatController: _repeatController,
                      onChanged: (controller) {
                        setState(() => _repeatController = controller);
                        widget.onRepeatChanged?.call(controller);
                      },
                    ),

                    // Bookmark
                    _ActionTile(
                      icon: widget.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      label: widget.isBookmarked ? 'Remove Bookmark' : 'Add Bookmark',
                      onTap: widget.onBookmark,
                      iconColor: widget.isBookmarked ? palette.warning : palette.textPrimary,
                    ),

                    // Copy
                    _ActionTile(
                      icon: Icons.copy,
                      label: 'Copy Reference',
                      onTap: widget.onCopy,
                      iconColor: palette.textPrimary,
                    ),

                    // Share
                    _ActionTile(
                      icon: Icons.share,
                      label: 'Share',
                      onTap: widget.onShare,
                      iconColor: palette.textPrimary,
                    ),
                  ],
                ),
              ),

              // Dismiss button
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: SecondaryButton(
                  label: 'Close',
                  icon: Icons.close,
                  expand: true,
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onDismiss?.call();
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return ListTile(
      leading: Icon(icon, color: iconColor ?? palette.textPrimary, size: AppSizes.iconLg),
      title: Text(label, style: textTheme.bodyLarge?.copyWith(color: palette.textPrimary)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
    );
  }
}

class _RepeatSelectorTile extends StatelessWidget {
  const _RepeatSelectorTile({
    required this.repeatController,
    required this.onChanged,
  });

  final QuranRepeatController repeatController;
  final ValueChanged<QuranRepeatController> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Repeat',
            style: textTheme.labelLarge?.copyWith(
              color: palette.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: RepeatOption.all.map((option) {
              final bool isSelected = repeatController.repeatCount == option.value;
              return FilterChip(
                label: Text(option.label),
                selected: isSelected,
                onSelected: (_) => onChanged(option.toController()),
                selectedColor: palette.primaryContainer,
                checkmarkColor: palette.onPrimaryContainer,
                labelStyle: textTheme.bodyMedium?.copyWith(
                  color: isSelected ? palette.onPrimaryContainer : palette.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                side: BorderSide(
                  color: isSelected ? palette.primary : palette.divider,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}