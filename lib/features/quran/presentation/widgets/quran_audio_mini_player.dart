import 'package:flutter/material.dart';
import '../../../../core/constants/app_palette.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/extensions/build_context_extensions.dart';
import '../../domain/audio/quran_audio_player.dart';
import '../../domain/audio/quran_repeat_controller.dart';
import '../../domain/models/quran_ayah_reference.dart';

/// A compact audio mini-player that appears when audio is playing.
///
/// Shows current ayah, playback controls, progress, and repeat count.
/// Designed to stay visible while navigating pages.
class QuranAudioMiniPlayer extends StatelessWidget {
  const QuranAudioMiniPlayer({
    super.key,
    required this.player,
    required this.repeatController,
    this.onTapExpand,
    this.onDismiss,
  });

  final QuranAudioPlayer player;
  final QuranRepeatController repeatController;
  final VoidCallback? onTapExpand;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final AppPalette palette = context.palette;
    final TextTheme textTheme = context.textTheme;

    return StreamBuilder<QuranAudioPlayerState>(
      stream: player.stateStream,
      initialData: player.state,
      builder: (context, stateSnapshot) {
        final QuranAudioPlayerState state = stateSnapshot.data ?? QuranAudioPlayerState.idle;

        if (state == QuranAudioPlayerState.idle || state == QuranAudioPlayerState.error) {
          return const SizedBox.shrink();
        }

        return StreamBuilder<QuranAudioProgress>(
          stream: player.progressStream,
          builder: (context, progressSnapshot) {
            final QuranAudioProgress? progress = progressSnapshot.data;

            return Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: palette.surface,
                border: Border(
                  top: BorderSide(color: palette.divider, width: 0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(26),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: <Widget>[
                    // Dismiss button
                    IconButton(
                      icon: Icon(Icons.close, size: AppSizes.iconMd, color: palette.textMuted),
                      onPressed: onDismiss,
                      tooltip: 'Dismiss player',
                    ),
                    const SizedBox(width: AppSpacing.xs),

                    // Ayah reference
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            progress?.currentAyah.displayReference ?? 'Quran',
                            style: textTheme.bodyMedium?.copyWith(
                              color: palette.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (repeatController.isInfinite || repeatController.effectiveCount > 1)
                            Text(
                              'Repeat: ${repeatController.toString()}',
                              style: textTheme.bodySmall?.copyWith(
                                color: palette.secondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Progress bar
                    if (progress != null && progress.duration.inMilliseconds > 0)
                      SizedBox(
                        width: 120,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            LinearProgressIndicator(
                              value: progress.progressFraction.clamp(0.0, 1.0),
                              backgroundColor: palette.divider,
                              valueColor: AlwaysStoppedAnimation<Color>(palette.primary),
                              minHeight: 3,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              _formatDuration(progress.position),
                              style: textTheme.labelSmall?.copyWith(
                                color: palette.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(width: AppSpacing.sm),

                    // Playback controls
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          icon: Icon(
                            Icons.skip_previous,
                            size: AppSizes.iconLg,
                            color: palette.textPrimary,
                          ),
                          onPressed: () => player.previousAyah(),
                          tooltip: 'Previous ayah',
                        ),
                        IconButton(
                          icon: Icon(
                            state == QuranAudioPlayerState.playing
                                ? Icons.pause
                                : Icons.play_arrow,
                            size: AppSizes.iconLg,
                            color: palette.primary,
                          ),
                          onPressed: () {
                            if (state == QuranAudioPlayerState.playing) {
                              player.pause();
                            } else {
                              player.play();
                            }
                          },
                          tooltip: state == QuranAudioPlayerState.playing ? 'Pause' : 'Play',
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.skip_next,
                            size: AppSizes.iconLg,
                            color: palette.textPrimary,
                          ),
                          onPressed: () => player.nextAyah(),
                          tooltip: 'Next ayah',
                        ),
                      ],
                    ),

                    const SizedBox(width: AppSpacing.xs),

                    // Expand button
                    IconButton(
                      icon: Icon(Icons.expand_more, size: AppSizes.iconMd, color: palette.textMuted),
                      onPressed: onTapExpand,
                      tooltip: 'Expand player',
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDuration(Duration d) {
    final int minutes = d.inMinutes.remainder(60);
    final int seconds = d.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}