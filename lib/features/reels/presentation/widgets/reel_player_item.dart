import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../audio/presentation/providers/audio_player_notifier.dart';
import '../../domain/entities/reel.dart';
import '../providers/reels_provider.dart';

class ReelPlayerItem extends ConsumerStatefulWidget {
  final Reel reel;
  final bool isActive;

  const ReelPlayerItem({
    super.key,
    required this.reel,
    required this.isActive,
  });

  @override
  ConsumerState<ReelPlayerItem> createState() => _ReelPlayerItemState();
}

class _ReelPlayerItemState extends ConsumerState<ReelPlayerItem> {
  YoutubePlayerController? _controller;
  bool _isPlaying = false;
  bool _showPlayPauseOverlay = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) {
      _initPlayer();
    }
  }

  @override
  void didUpdateWidget(covariant ReelPlayerItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _initPlayer();
    } else if (!widget.isActive && oldWidget.isActive) {
      _disposePlayer();
    }
  }

  void _initPlayer() {
    _pauseGlobalAudio();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.reel.youtubeVideoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: false,
        showFullscreenButton: false,
        mute: false,
        loop: true,
        strictRelatedVideos: true,
      ),
    );

    setState(() {
      _isPlaying = true;
    });
  }

  void _disposePlayer() {
    try {
      _controller?.pauseVideo();
      _controller?.close();
    } catch (_) {}
    _controller = null;
    if (mounted) {
      setState(() {
        _isPlaying = false;
      });
    }
  }

  void _pauseGlobalAudio() {
    ref.read(audioPlayerProvider.notifier).pause();
  }

  void _togglePlayPause() {
    if (_controller == null) return;

    if (_isPlaying) {
      _controller!.pauseVideo();
      setState(() {
        _isPlaying = false;
        _showPlayPauseOverlay = true;
      });
    } else {
      _pauseGlobalAudio();
      _controller!.playVideo();
      setState(() {
        _isPlaying = true;
        _showPlayPauseOverlay = true;
      });
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          setState(() => _showPlayPauseOverlay = false);
        }
      });
    }
  }

  void _navigateToMushaf() {
    _controller?.pauseVideo();
    context.push('/mushaf/surah/${widget.reel.surahNumber}?ayah=${widget.reel.startAyah}');
  }

  @override
  void dispose() {
    _disposePlayer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final reel = widget.reel;
    final thumbnailUrl = 'https://img.youtube.com/vi/${reel.youtubeVideoId}/hqdefault.jpg';

    return Container(
      color: Colors.black,
      child: GestureDetector(
        onTap: _togglePlayPause,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 1. High-Resolution Thumbnail (Always displayed as baseline background)
            Image.network(
              thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: Colors.black,
                child: Center(
                  child: Icon(
                    Icons.movie_creation_outlined,
                    size: 64,
                    color: theme.goldAccent.withValues(alpha: 0.3),
                  ),
                ),
              ),
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    color: theme.goldAccent,
                  ),
                );
              },
            ),

            // 2. Active YouTube Player (Instantiated ONLY when page is active)
            if (widget.isActive && _controller != null)
              Center(
                child: YoutubePlayer(
                  controller: _controller!,
                  aspectRatio: 9 / 16,
                ),
              ),

            // 3. Dark Semi-transparent Gradient Overlay for legibility
            IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: 0.75),
                      Colors.transparent,
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.85),
                    ],
                    stops: const [0.0, 0.25, 0.6, 1.0],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),

            // 4. Center Play/Pause Animated Overlay Button
            if (!_isPlaying || _showPlayPauseOverlay)
              Center(
                child: AnimatedOpacity(
                  opacity: _showPlayPauseOverlay || !_isPlaying ? 0.9 : 0.0,
                  duration: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.5),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white38, width: 2),
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

            // 5. Side Action Buttons (Favorite, Share, Mushaf)
            Positioned(
              left: 16, // RTL placement: Left side for floating action column
              bottom: 110,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Favorite Button
                  IconButton(
                    iconSize: 32,
                    icon: Icon(
                      reel.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: reel.isLiked ? Colors.redAccent : Colors.white,
                    ),
                    onPressed: () {
                      ref.read(reelsProvider.notifier).toggleLike(reel.id);
                    },
                  ),
                  const SizedBox(height: 16),
                  // Share Button
                  IconButton(
                    iconSize: 28,
                    icon: const Icon(Icons.share_rounded, color: Colors.white),
                    onPressed: () {
                      Share.share(
                        'استمع وتأمل تلاوة خاشعة لـ ${reel.reciterName} - سورة ${reel.surahNameArabic}\nhttps://youtu.be/${reel.youtubeVideoId}',
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  // Mushaf Shortcut Floating Button
                  InkWell(
                    onTap: _navigateToMushaf,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: theme.goldAccent,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.goldAccent.withValues(alpha: 0.4),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 24),
                    ),
                  ),
                ],
              ),
            ),

            // 6. Bottom Info Overlay Box (Surah Chip, Reciter Name, Title, Mushaf Button)
            Positioned(
              right: 16,
              left: 80,
              bottom: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Floating Chip: "سورة {اسم السورة} - الآيات {startAyah}-{endAyah}"
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.goldAccent.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Text(
                      'سورة ${reel.surahNameArabic} - الآيات ${reel.startAyah}-${reel.endAyah}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Reciter Name Badge in Clean Arabic Typography
                  Row(
                    children: [
                      const Icon(Icons.person_rounded, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        reel.reciterName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(color: Colors.black, blurRadius: 4),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 6),

                  // Reel Title
                  Text(
                    reel.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                      shadows: [
                        Shadow(color: Colors.black, blurRadius: 4),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // "اقرأ في المصحف" Action Button
                  ElevatedButton.icon(
                    onPressed: _navigateToMushaf,
                    icon: const Icon(Icons.auto_stories_rounded, size: 18),
                    label: Text('اقرأ سورة ${reel.surahNameArabic} في المصحف'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.goldAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
