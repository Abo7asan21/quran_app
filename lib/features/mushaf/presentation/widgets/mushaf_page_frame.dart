import 'package:flutter/material.dart';
import '../../../../core/design_system/app_typography.dart';

/// Authentic Islamic Quran Border Painter with stepped nested corners and multi-tone strokes
class IslamicBorderPainter extends CustomPainter {
  final Color goldColor;
  final Color greenAccentColor;

  IslamicBorderPainter({
    this.goldColor = const Color(0xFFD4AF37),
    this.greenAccentColor = const Color(0xFF1B4332),
  });

  @override
  void paint(Canvas canvas, Size size) {
    final goldPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final thinGoldPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.40)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final greenPaint = Paint()
      ..color = greenAccentColor.withValues(alpha: 0.60)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    // 1. Outer rounded boundary
    final outerRect = Rect.fromLTWH(3, 3, size.width - 6, size.height - 6);
    canvas.drawRRect(RRect.fromRectAndRadius(outerRect, const Radius.circular(10.0)), goldPaint);

    // 2. Middle emerald green accent stroke
    final middleRect = Rect.fromLTWH(6.5, 6.5, size.width - 13, size.height - 13);
    canvas.drawRRect(RRect.fromRectAndRadius(middleRect, const Radius.circular(8.0)), greenPaint);

    // 3. Inner fine gold stroke
    final innerRect = Rect.fromLTWH(9.5, 9.5, size.width - 19, size.height - 19);
    canvas.drawRRect(RRect.fromRectAndRadius(innerRect, const Radius.circular(6.0)), thinGoldPaint);

    // 4. Four Stepped Islamic Corner Ornaments
    const cornerSize = 18.0;
    _drawCornerAccent(canvas, goldPaint, 9.5, 9.5, 1, 1, cornerSize); // Top-Left
    _drawCornerAccent(canvas, goldPaint, size.width - 9.5, 9.5, -1, 1, cornerSize); // Top-Right
    _drawCornerAccent(canvas, goldPaint, 9.5, size.height - 9.5, 1, -1, cornerSize); // Bottom-Left
    _drawCornerAccent(canvas, goldPaint, size.width - 9.5, size.height - 9.5, -1, -1, cornerSize); // Bottom-Right
  }

  void _drawCornerAccent(
    Canvas canvas,
    Paint paint,
    double x,
    double y,
    double dx,
    double dy,
    double size,
  ) {
    final path = Path();
    path.moveTo(x + dx * size, y);
    path.lineTo(x + dx * 5.0, y);
    path.lineTo(x + dx * 5.0, y + dy * 5.0);
    path.lineTo(x, y + dy * 5.0);
    path.lineTo(x, y + dy * size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant IslamicBorderPainter oldDelegate) =>
      oldDelegate.goldColor != goldColor || oldDelegate.greenAccentColor != greenAccentColor;
}

/// Ornate Islamic Page Frame enclosing the interactive Quran text
class MushafPageFrame extends StatelessWidget {
  final int pageNumber;
  final String surahName;
  final int juzNumber;
  final int hizbNumber;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onHomeTap;
  final VoidCallback? onSearchTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onCardsModeTap;
  final Widget child;

  const MushafPageFrame({
    super.key,
    required this.pageNumber,
    required this.surahName,
    required this.juzNumber,
    required this.hizbNumber,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onHomeTap,
    this.onSearchTap,
    this.onSettingsTap,
    this.onCardsModeTap,
    required this.child,
  });

  static String toArabicDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0C0E), // Deep Quranic Dark canvas
      padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 6.0),
      child: CustomPaint(
        painter: IslamicBorderPainter(
          goldColor: const Color(0xFFD4AF37),
          greenAccentColor: const Color(0xFF1B4332),
        ),
        child: Container(
          margin: const EdgeInsets.all(10.0),
          decoration: BoxDecoration(
            color: const Color(0xFF101216),
            borderRadius: BorderRadius.circular(6.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. TOP HEADER BAR
              Container(
                height: 42.0,
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF16191E),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(5.0)),
                  border: Border(
                    bottom: BorderSide(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Right: Surah Name in ornamental Arabic font
                      Expanded(
                        child: Text(
                          'سُورَةُ $surahName',
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.tafsirStyle(
                            fontSize: 15.5,
                            color: const Color(0xFFD4AF37),
                          ).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),

                      // Left action buttons: Home, Search, Bookmark, Cards Mode
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (onCardsModeTap != null)
                            IconButton(
                              icon: const Icon(Icons.format_list_bulleted_rounded, color: Colors.white70, size: 20.0),
                              tooltip: 'الانتقال إلى وضع البطاقات',
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              constraints: const BoxConstraints(),
                              onPressed: onCardsModeTap,
                            ),
                          if (onSearchTap != null)
                            IconButton(
                              icon: const Icon(Icons.search_rounded, color: Colors.white70, size: 20.0),
                              tooltip: 'البحث والفهرس',
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              constraints: const BoxConstraints(),
                              onPressed: onSearchTap,
                            ),
                          IconButton(
                            icon: const Icon(Icons.home_outlined, color: Colors.white70, size: 20.0),
                            tooltip: 'الرئيسية',
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            constraints: const BoxConstraints(),
                            onPressed: onHomeTap,
                          ),
                          IconButton(
                            icon: Icon(
                              isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              color: isBookmarked ? const Color(0xFFFFD700) : Colors.white70,
                              size: 20.0,
                            ),
                            tooltip: isBookmarked ? 'إزالة الفاصلة' : 'حفظ فاصلة للصفحة',
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            constraints: const BoxConstraints(),
                            onPressed: onToggleBookmark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // 2. MIDDLE FLOWING INTERACTIVE ARABIC TEXT
              Expanded(
                child: child,
              ),

              // 3. BOTTOM FOOTER BAR
              Container(
                height: 38.0,
                padding: const EdgeInsets.symmetric(horizontal: 14.0),
                decoration: BoxDecoration(
                  color: const Color(0xFF16191E),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(5.0)),
                  border: Border(
                    top: BorderSide(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                      width: 1.0,
                    ),
                  ),
                ),
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Right: Juz
                      Text(
                        'الجزء ${toArabicDigits(juzNumber)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),

                      // Center: Page number badge ( ١ )
                      InkWell(
                        onTap: onSettingsTap,
                        borderRadius: BorderRadius.circular(12.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 2.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12.0),
                            border: Border.all(
                              color: const Color(0xFFD4AF37).withValues(alpha: 0.45),
                              width: 0.8,
                            ),
                          ),
                          child: Text(
                            '( ${toArabicDigits(pageNumber)} )',
                            style: const TextStyle(
                              fontSize: 13.0,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFD4AF37),
                            ),
                          ),
                        ),
                      ),

                      // Left: Hizb
                      Text(
                        'الحزب ${toArabicDigits(hizbNumber)}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
