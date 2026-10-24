import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../providers/unified_audio_notifier.dart';

class MiniPlayerDock extends ConsumerWidget {
  const MiniPlayerDock({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(unifiedAudioPlayerProvider);
    final theme = context.quranTheme;

    if (!audioState.isDockVisible || !audioState.hasActiveAudio) {
      return const SizedBox.shrink();
    }

    final double progress = (audioState.duration.inMilliseconds > 0)
        ? (audioState.position.inMilliseconds /
                audioState.duration.inMilliseconds)
            .clamp(0.0, 1.0)
        : 0.0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.surfaceColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: theme.goldAccent.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top Linear Progress Bar
            LinearProgressIndicator(
              value: audioState.isLoading ? null : progress,
              backgroundColor: theme.goldAccent.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.goldAccent,
              ),
              minHeight: 3,
            ),
            InkWell(
              onTap: () {
                if (audioState.targetRoute != null &&
                    audioState.targetRoute!.isNotEmpty) {
                  context.push(audioState.targetRoute!);
                }
              },
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    // Play/Pause / Loading Button
                    Material(
                      color: theme.goldAccent,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          ref
                              .read(unifiedAudioPlayerProvider.notifier)
                              .togglePlayPause();
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: audioState.isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  audioState.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title and Reciter info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            audioState.title.isNotEmpty
                                ? audioState.title
                                : 'جاري التشغيل...',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: theme.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            audioState.reciterName,
                            style: TextStyle(
                              fontSize: 11,
                              color: theme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // 10s Rewind button
                    IconButton(
                      icon: Icon(
                        Icons.replay_10_rounded,
                        size: 22,
                        color: theme.textSecondary,
                      ),
                      tooltip: 'إرجاع 10 ثوانٍ',
                      onPressed: () {
                        ref
                            .read(unifiedAudioPlayerProvider.notifier)
                            .seekBackward10Seconds();
                      },
                    ),
                    // 10s Forward button
                    IconButton(
                      icon: Icon(
                        Icons.forward_10_rounded,
                        size: 22,
                        color: theme.textSecondary,
                      ),
                      tooltip: 'تقديم 10 ثوانٍ',
                      onPressed: () {
                        ref
                            .read(unifiedAudioPlayerProvider.notifier)
                            .seekForward10Seconds();
                      },
                    ),
                    // Close button
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: theme.textSecondary.withValues(alpha: 0.7),
                      ),
                      tooltip: 'إغلاق',
                      onPressed: () {
                        ref
                            .read(unifiedAudioPlayerProvider.notifier)
                            .stopAndDismiss();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
