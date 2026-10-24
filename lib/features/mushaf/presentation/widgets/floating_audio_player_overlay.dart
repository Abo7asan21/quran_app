import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../providers/mushaf_providers.dart';

class FloatingAudioPlayerOverlay extends ConsumerStatefulWidget {
  final VoidCallback onOpenAudioSettings;

  const FloatingAudioPlayerOverlay({
    super.key,
    required this.onOpenAudioSettings,
  });

  @override
  ConsumerState<FloatingAudioPlayerOverlay> createState() => _FloatingAudioPlayerOverlayState();
}

class _FloatingAudioPlayerOverlayState extends ConsumerState<FloatingAudioPlayerOverlay> {
  Offset? _position;
  final double _cardWidth = 340.0;
  final double _cardHeight = 160.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _clampPosition();
  }

  void _clampPosition() {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final padding = mediaQuery.padding;

    final minX = padding.left + 8.0;
    final maxX = (screenSize.width - _cardWidth - padding.right - 8.0).clamp(minX, double.infinity);
    final minY = padding.top + 56.0;
    final maxY = (screenSize.height - _cardHeight - padding.bottom - 60.0).clamp(minY, double.infinity);

    final Offset current = _position ?? ref.read(floatingPlayerOffsetProvider);
    final clamped = Offset(
      current.dx.clamp(minX, maxX),
      current.dy.clamp(minY, maxY),
    );

    if (_position != clamped) {
      setState(() {
        _position = clamped;
      });
    }
  }

  void _resetPosition() {
    final mediaQuery = MediaQuery.of(context);
    final screenSize = mediaQuery.size;
    final padding = mediaQuery.padding;

    final defaultX = ((screenSize.width - _cardWidth) / 2).clamp(padding.left + 8.0, screenSize.width - _cardWidth - 8.0);
    final defaultY = screenSize.height - _cardHeight - padding.bottom - 70.0;

    final resetOffset = Offset(defaultX, defaultY);
    setState(() {
      _position = resetOffset;
    });
    ref.read(floatingPlayerOffsetProvider.notifier).state = resetOffset;
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final audioState = ref.watch(audioPlayerProvider);
    final isPlayerVisible = ref.watch(floatingPlayerVisibleProvider);

    if (!isPlayerVisible && !audioState.hasActiveAudio) {
      return const SizedBox.shrink();
    }

    _position ??= ref.watch(floatingPlayerOffsetProvider);

    return Positioned(
      left: _position!.dx,
      top: _position!.dy,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20.0),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
          child: Container(
            width: _cardWidth,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.85), // Liquid Glass dark styling
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(
                color: theme.goldAccent.withValues(alpha: 0.4),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 20.0,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Dedicated Drag Handle Bar (Dragging only starts here!)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanUpdate: (details) {
                    final mediaQuery = MediaQuery.of(context);
                    final screenSize = mediaQuery.size;
                    final padding = mediaQuery.padding;

                    final minX = padding.left + 6.0;
                    final maxX = (screenSize.width - _cardWidth - padding.right - 6.0).clamp(minX, double.infinity);
                    final minY = padding.top + 50.0;
                    final maxY = (screenSize.height - _cardHeight - padding.bottom - 60.0).clamp(minY, double.infinity);

                    setState(() {
                      final newX = (_position!.dx + details.delta.dx).clamp(minX, maxX);
                      final newY = (_position!.dy + details.delta.dy).clamp(minY, maxY);
                      _position = Offset(newX, newY);
                    });
                    ref.read(floatingPlayerOffsetProvider.notifier).state = _position!;
                  },
                  child: Container(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 6.0, left: 12.0, right: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Reset Position Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: Icon(Icons.my_location_rounded, size: 16, color: theme.textSecondary),
                          tooltip: 'إعادة ضبط موضع المشغل',
                          onPressed: _resetPosition,
                        ),

                        // Center Grip Handle Pill
                        Container(
                          width: 36.0,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: theme.goldAccent.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(2.5),
                          ),
                        ),

                        // Close Button
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.close_rounded, size: 18, color: Colors.white70),
                          tooltip: 'إغلاق المشغل وإيقاف التلاوة',
                          onPressed: () {
                            ref.read(audioPlayerProvider.notifier).stopAndDismiss();
                            ref.read(floatingPlayerVisibleProvider.notifier).state = false;
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Metadata Row: Surah Name, Ayah Number & Reciter
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 2.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7.0),
                        decoration: BoxDecoration(
                          color: theme.goldAccent.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          audioState.isPlaying ? Icons.record_voice_over_rounded : Icons.mic_none_rounded,
                          size: 18,
                          color: theme.goldAccent,
                        ),
                      ),
                      const SizedBox(width: 10.0),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              audioState.isFullSurahMode
                                  ? 'سورة ${audioState.currentSurahNameArabic ?? ""} (تلاوة كاملة)'
                                  : 'سورة ${audioState.currentSurahNameArabic ?? ""} — آية ${audioState.currentAyahNumber ?? 1}',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              audioState.currentReciter.nameArabic,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: theme.goldAccent,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),

                      // Audio Settings Button
                      IconButton(
                        icon: Icon(Icons.tune_rounded, size: 20, color: theme.goldAccent),
                        tooltip: 'إعدادات التلاوة والتكرار',
                        onPressed: widget.onOpenAudioSettings,
                      ),
                    ],
                  ),
                ),

                // 3. Progress Slider & Timestamps
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10.0),
                  child: Row(
                    children: [
                      Text(
                        _formatDuration(audioState.position),
                        style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            trackHeight: 3.0,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.0),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 10.0),
                            activeTrackColor: theme.goldAccent,
                            inactiveTrackColor: Colors.white24,
                            thumbColor: theme.goldAccent,
                          ),
                          child: Slider(
                            value: (audioState.duration.inMilliseconds > 0)
                                ? (audioState.position.inMilliseconds / audioState.duration.inMilliseconds)
                                    .clamp(0.0, 1.0)
                                : 0.0,
                            onChanged: (val) {
                              if (audioState.duration.inMilliseconds > 0) {
                                final targetMs = (val * audioState.duration.inMilliseconds).round();
                                ref.read(audioPlayerProvider.notifier).seek(Duration(milliseconds: targetMs));
                              }
                            },
                          ),
                        ),
                      ),
                      Text(
                        _formatDuration(audioState.duration),
                        style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                      ),
                    ],
                  ),
                ),

                // 4. Playback Controls Row: 10s back, Prev, Play/Pause, Next, 10s forward
                Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // -10s seek
                      IconButton(
                        icon: const Icon(Icons.replay_10_rounded, size: 20, color: Colors.white70),
                        tooltip: 'رجوع 10 ثوانٍ',
                        onPressed: () => ref.read(audioPlayerProvider.notifier).skipPrevious(),
                      ),

                      // Previous Ayah
                      IconButton(
                        icon: const Icon(Icons.skip_previous_rounded, size: 24, color: Colors.white),
                        tooltip: 'الآية السابقة',
                        onPressed: () => ref.read(audioPlayerProvider.notifier).skipPrevious(),
                      ),

                      // Play / Pause / Loading
                      GestureDetector(
                        onTap: () => ref.read(audioPlayerProvider.notifier).togglePlayPause(),
                        child: Container(
                          width: 44.0,
                          height: 44.0,
                          decoration: BoxDecoration(
                            color: theme.goldAccent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: theme.goldAccent.withValues(alpha: 0.4),
                                blurRadius: 10.0,
                              ),
                            ],
                          ),
                          child: audioState.isLoading
                              ? const Center(
                                  child: SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.black,
                                    ),
                                  ),
                                )
                              : Icon(
                                  audioState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                  color: Colors.black,
                                  size: 26,
                                ),
                        ),
                      ),

                      // Next Ayah
                      IconButton(
                        icon: const Icon(Icons.skip_next_rounded, size: 24, color: Colors.white),
                        tooltip: 'الآية التالية',
                        onPressed: () => ref.read(audioPlayerProvider.notifier).skipNext(),
                      ),

                      // +10s seek
                      IconButton(
                        icon: const Icon(Icons.forward_10_rounded, size: 20, color: Colors.white70),
                        tooltip: 'تقديم 10 ثوانٍ',
                        onPressed: () => ref.read(audioPlayerProvider.notifier).skipNext(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
