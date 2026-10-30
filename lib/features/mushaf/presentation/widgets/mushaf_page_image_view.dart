import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/design_system/responsive_layout.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../providers/mushaf_providers.dart';
import 'mushaf_page_text_view.dart';

/// Authentic warm paper tones matching the printed Madinah Mushaf
const Color kMadinahPaperCream = Color(0xFFF7F4EB);
const Color kMadinahPageBg = Color(0xFFFBF9F4);
const Color kIslamicTeal = Color(0xFF185C46);

class MushafPageImageView extends ConsumerStatefulWidget {
  final int pageNumber;
  final ValueChanged<Ayah> onAyahTap;
  final ValueChanged<Ayah>? onAyahLongPress;
  final VoidCallback? onToggleControls;

  const MushafPageImageView({
    super.key,
    required this.pageNumber,
    required this.onAyahTap,
    this.onAyahLongPress,
    this.onToggleControls,
  });

  @override
  ConsumerState<MushafPageImageView> createState() => _MushafPageImageViewState();
}

class _MushafPageImageViewState extends ConsumerState<MushafPageImageView> {
  final TransformationController _transformationController = TransformationController();
  bool _useFallbackUrl = false;
  bool _isOfflineError = false;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _onDoubleTap() {
    if (_transformationController.value != Matrix4.identity()) {
      _transformationController.value = Matrix4.identity();
    } else {
      final zoomMatrix = Matrix4.diagonal3Values(2.0, 2.0, 1.0);
      _transformationController.value = zoomMatrix;
    }
  }

  void _handlePageLongPress(List<Ayah> pageAyahs) {
    if (pageAyahs.isEmpty) return;
    if (widget.onAyahLongPress != null) {
      widget.onAyahLongPress!(pageAyahs.first);
    } else {
      _showPageAyahsModal(context, pageAyahs);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageAyahsAsync = ref.watch(mushafPageAyahsProvider(widget.pageNumber));
    final pageAyahs = pageAyahsAsync.asData?.value ?? [];

    final pagePad3 = widget.pageNumber.toString().padLeft(3, '0');
    // Primary URL: High-res Tajweed colored Madinah Mushaf
    final ksuTajweedUrl = 'https://quran.ksu.edu.sa/tajweed_pages/${widget.pageNumber}.png';
    // Fallback URL: Quran.com 1024px Madinah Mushaf
    final quranComUrl = 'https://android.quran.com/data/width_1024/page$pagePad3.png';

    final activeUrl = _useFallbackUrl ? quranComUrl : ksuTajweedUrl;

    if (_isOfflineError) {
      return Container(
        color: kMadinahPaperCream,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: kMadinahPageBg,
              borderRadius: BorderRadius.circular(12.0),
              border: Border.all(color: Colors.brown.withValues(alpha: 0.2)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10.0,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 42, color: kIslamicTeal),
                const SizedBox(height: 12),
                Text(
                  'صفحة ${widget.pageNumber}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: kIslamicTeal,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'تعذر تحميل صورة مصحف المدينة عالية الدقة عبر الإنترنت.\nيمكنك عرض النص القرآني المحفوظ محلياً أو إعادة المحاولة.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.black87, height: 1.6),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kIslamicTeal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('إعادة المحاولة'),
                      onPressed: () {
                        setState(() {
                          _isOfflineError = false;
                          _useFallbackUrl = !_useFallbackUrl;
                        });
                      },
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: kIslamicTeal,
                        side: const BorderSide(color: kIslamicTeal),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: const Text('عرض النص'),
                      onPressed: () {
                        _showPageAyahsModal(context, pageAyahs);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      color: kMadinahPaperCream, // Authentic warm Madinah Mushaf paper cream
      child: Stack(
        children: [
          // Centered authentic 15-line Madinah Mushaf page with balanced padding, crisp margins, and proper elevation
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: kMadinahPageBg,
                borderRadius: BorderRadius.circular(6.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10.0,
                    spreadRadius: 1.0,
                    offset: const Offset(0, 3),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 3.0,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6.0),
                child: GestureDetector(
                  onTap: widget.onToggleControls,
                  onDoubleTap: _onDoubleTap,
                  onLongPress: () => _handlePageLongPress(pageAyahs),
                  child: InteractiveViewer(
                    transformationController: _transformationController,
                    minScale: 1.0,
                    maxScale: 3.5,
                    child: CachedNetworkImage(
                      imageUrl: activeUrl,
                      fit: BoxFit.contain,
                      fadeInDuration: const Duration(milliseconds: 180),
                      placeholder: (context, url) => MushafPageShimmer(pageNumber: widget.pageNumber),
                      errorWidget: (context, url, error) {
                        if (!_useFallbackUrl) {
                          // Try secondary URL before failing
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted) {
                              setState(() {
                                _useFallbackUrl = true;
                              });
                            }
                          });
                          return MushafPageShimmer(pageNumber: widget.pageNumber);
                        } else {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && !_isOfflineError) {
                              setState(() {
                                _isOfflineError = true;
                              });
                            }
                          });
                          return const SizedBox.shrink();
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Floating Quick Pill for page Ayahs
          if (pageAyahs.isNotEmpty)
            Positioned(
              bottom: 12.0,
              left: 18.0,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(20.0),
                  onTap: () => _showPageAyahsModal(context, pageAyahs),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                    decoration: BoxDecoration(
                      color: kIslamicTeal.withValues(alpha: 0.90),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: const Color(0xFFE2C98A).withValues(alpha: 0.6),
                        width: 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6.0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.format_list_bulleted_rounded,
                          size: 14.0,
                          color: Color(0xFFE2C98A),
                        ),
                        const SizedBox(width: 6.0),
                        Text(
                          'آيات الصفحة (${pageAyahs.length})',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showPageAyahsModal(BuildContext context, List<Ayah> ayahs) {
    showAdaptiveModal(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isTablet = context.isTablet;
        final borderRadius = isTablet
            ? BorderRadius.circular(24.0)
            : const BorderRadius.vertical(top: Radius.circular(24.0));
        return Container(
          height: isTablet
              ? MediaQuery.sizeOf(context).height * 0.70
              : MediaQuery.sizeOf(context).height * 0.72,
          decoration: BoxDecoration(
            color: const Color(0xFF13171A),
            borderRadius: borderRadius,
          ),
          child: Column(
            children: [
              if (!isTablet)
                Container(
                  margin: const EdgeInsets.only(top: 12.0, bottom: 8.0),
                  width: 44.0,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2C98A).withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                )
              else
                const SizedBox(height: 12.0),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'آيات صفحة ${widget.pageNumber}',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE2C98A),
                      ),
                    ),
                    Text(
                      '${ayahs.length} آيات',
                      style: const TextStyle(fontSize: 12.0, color: Colors.white60),
                    ),
                  ],
                ),
              ),
              const Divider(color: Colors.white12, height: 1.0),
              Expanded(
                child: MushafPageTextView(
                  pageNumber: widget.pageNumber,
                  onAyahTap: (ayah) {
                    Navigator.pop(context);
                    widget.onAyahTap(ayah);
                  },
                  onAyahLongPress: (ayah) {
                    Navigator.pop(context);
                    if (widget.onAyahLongPress != null) {
                      widget.onAyahLongPress!(ayah);
                    } else {
                      widget.onAyahTap(ayah);
                    }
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

/// Shimmer placeholder simulating an authentic 15-line Quran page on warm cream paper
class MushafPageShimmer extends StatefulWidget {
  final int pageNumber;
  const MushafPageShimmer({super.key, required this.pageNumber});

  @override
  State<MushafPageShimmer> createState() => _MushafPageShimmerState();
}

class _MushafPageShimmerState extends State<MushafPageShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) {
        final val = _anim.value;
        final baseColor = Color.lerp(
          const Color(0xFFF2EEE4),
          const Color(0xFFFAF7EE),
          val,
        )!;
        final lineColor = Color.lerp(
          const Color(0xFFDFD9CA),
          const Color(0xFFEBE6D8),
          val,
        )!;

        return Container(
          color: baseColor,
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 18.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Simulated top decorative frame
              Container(
                height: 34.0,
                decoration: BoxDecoration(
                  color: lineColor,
                  borderRadius: BorderRadius.circular(6.0),
                ),
              ),
              const SizedBox(height: 8.0),
              // 15 lines of authentic Mushaf text placeholders
              for (int i = 0; i < 14; i++)
                Container(
                  height: 11.0,
                  margin: const EdgeInsets.symmetric(vertical: 3.5),
                  decoration: BoxDecoration(
                    color: lineColor.withValues(alpha: i % 2 == 0 ? 0.75 : 0.55),
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                ),
              const SizedBox(height: 4.0),
              Text(
                '— صفحة ${widget.pageNumber} —',
                style: TextStyle(
                  color: Colors.brown.withValues(alpha: 0.45),
                  fontSize: 12.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
