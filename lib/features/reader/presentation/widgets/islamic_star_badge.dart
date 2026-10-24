import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../app/theme/quran_theme_extension.dart';

/// 8-pointed Islamic Star Badge (Rub el Hizb geometry) displaying Surah numbers
class IslamicStarBadge extends StatelessWidget {
  final int number;
  final double size;
  final Color? color;
  final Color? textColor;

  const IslamicStarBadge({
    super.key,
    required this.number,
    this.size = 44.0,
    this.color,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final starColor = color ?? theme.goldAccent;
    final numberColor = textColor ?? theme.textPrimary;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _IslamicStarPainter(starColor),
          ),
          Text(
            '$number',
            style: TextStyle(
              fontSize: size * 0.38,
              fontWeight: FontWeight.bold,
              color: numberColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _IslamicStarPainter extends CustomPainter {
  final Color color;

  _IslamicStarPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.05
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.42;

    // Draw two overlapping rotated squares for 8-pointed star
    final path1 = _createSquarePath(center, radius, 0);
    final path2 = _createSquarePath(center, radius, math.pi / 4);

    canvas.drawPath(path1, paint);
    canvas.drawPath(path2, paint);

    // Subtle inner fill with low opacity
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path1, fillPaint);
    canvas.drawPath(path2, fillPaint);
  }

  Path _createSquarePath(Offset center, double radius, double angle) {
    final path = Path();
    for (int i = 0; i < 4; i++) {
      final currentAngle = angle + (i * math.pi / 2);
      final x = center.dx + radius * math.cos(currentAngle);
      final y = center.dy + radius * math.sin(currentAngle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _IslamicStarPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
