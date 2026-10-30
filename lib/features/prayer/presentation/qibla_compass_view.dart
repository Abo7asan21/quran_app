import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/prayer/location_notifier.dart';
import '../../../../core/prayer/prayer_times_service.dart';
import 'providers/prayer_providers.dart';

/// Qibla Compass View providing strict astronomical bearing calculations,
/// sensor heading tracking, haptic alignment feedback, and authentic Islamic compass dial.
class QiblaCompassView extends ConsumerStatefulWidget {
  const QiblaCompassView({super.key});

  @override
  ConsumerState<QiblaCompassView> createState() => _QiblaCompassViewState();
}

class _QiblaCompassViewState extends ConsumerState<QiblaCompassView> {
  bool _wasFacingQibla = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final locationAsync = ref.watch(locationNotifierProvider);
    final compassAsync = ref.watch(compassEventProvider);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
      child: Column(
        children: [
          // 1. Location Header Card
          locationAsync.when(
            data: (loc) => _buildLocationCard(theme, loc.cityName, loc.latitude, loc.longitude),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          const SizedBox(height: 16),

          // 2. Qibla Bearing & Sensor Compass Dial
          locationAsync.when(
            data: (loc) {
              // Calculate True Qibla Bearing (Q) using astronomical formula
              final qiblaBearing = PrayerTimesService.calculateQibla(loc.latitude, loc.longitude);

              return compassAsync.when(
                data: (event) {
                  final rawHeading = event?.heading;
                  final hasSensor = rawHeading != null;
                  final heading = hasSensor ? (rawHeading + 360.0) % 360.0 : 0.0;

                  // Angular Difference between Phone Direction and Qibla:
                  // double diff = (qiblaBearing - heading + 360) % 360;
                  // if (diff > 180) diff -= 360;
                  double diff = (qiblaBearing - heading + 360.0) % 360.0;
                  if (diff > 180.0) diff -= 360.0;

                  // STRICT ALIGNMENT CONDITION: diff.abs() <= 3.0
                  final isFacingQibla = hasSensor && diff.abs() <= 3.0;

                  // Trigger haptic vibration once upon entering strict alignment
                  if (isFacingQibla && !_wasFacingQibla) {
                    HapticFeedback.mediumImpact();
                  }
                  _wasFacingQibla = isFacingQibla;

                  return Column(
                    children: [
                      // Status / Angle Header Badge
                      _buildStatusBadge(theme, isFacingQibla, qiblaBearing, diff, hasSensor),

                      const SizedBox(height: 24),

                      // Islamic Compass Dial
                      _buildCompassDial(
                        context: context,
                        theme: theme,
                        heading: heading,
                        qiblaBearing: qiblaBearing,
                        isFacingQibla: isFacingQibla,
                        diff: diff,
                        hasSensor: hasSensor,
                      ),

                      const SizedBox(height: 20),

                      // Guidance Hint (Turn left/right or aligned)
                      if (hasSensor) _buildTurnGuidance(theme, isFacingQibla, diff),

                      const SizedBox(height: 24),

                      // Sensor Calibration Note
                      _buildCalibrationCard(theme),
                    ],
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.all(40.0),
                  child: CircularProgressIndicator(),
                ),
                error: (err, _) => _buildSensorUnavailableCard(
                  theme,
                  PrayerTimesService.calculateQibla(loc.latitude, loc.longitude),
                ),
              );
            },
            loading: () => const Padding(
              padding: EdgeInsets.all(40.0),
              child: CircularProgressIndicator(),
            ),
            error: (err, _) => Center(
              child: Text(
                'تعذر تحديد الموقع الجغرافي لحساب القبلة',
                style: TextStyle(color: theme.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Location header card displaying city and precise coordinates
  Widget _buildLocationCard(
    QuranThemeExtension theme,
    String cityName,
    double latitude,
    double longitude,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: theme.borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: theme.isDark ? 0.2 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.location_on_rounded, color: theme.goldAccent, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              cityName,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: theme.textPrimary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: theme.goldAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: theme.goldAccent.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Text(
              '${longitude.toStringAsFixed(2)}°, ${latitude.toStringAsFixed(2)}°',
              style: TextStyle(
                fontSize: 12,
                color: theme.goldAccent,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Status badge showing exact Qibla bearing or alignment confirmation
  Widget _buildStatusBadge(
    QuranThemeExtension theme,
    bool isFacingQibla,
    double qiblaBearing,
    double diff,
    bool hasSensor,
  ) {
    const greenColor = Color(0xFF22C55E);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isFacingQibla
            ? greenColor.withValues(alpha: 0.18)
            : theme.goldAccent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isFacingQibla ? greenColor : theme.goldAccent,
          width: isFacingQibla ? 2.0 : 1.5,
        ),
        boxShadow: isFacingQibla
            ? [
                BoxShadow(
                  color: greenColor.withValues(alpha: 0.3),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFacingQibla ? Icons.check_circle_rounded : Icons.explore_rounded,
            color: isFacingQibla ? greenColor : theme.goldAccent,
            size: 22,
          ),
          const SizedBox(width: 10),
          Text(
            isFacingQibla
                ? 'أنت الآن تتجه نحو القبلة الشريفة 🕋'
                : 'زاوية القبلة: ${qiblaBearing.toStringAsFixed(1)}° من الشمال',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isFacingQibla ? greenColor : theme.goldAccent,
            ),
          ),
        ],
      ),
    );
  }

  /// Authentic Islamic Compass Dial with outer rotating dial, magnetic needle, and Kaaba marker
  Widget _buildCompassDial({
    required BuildContext context,
    required QuranThemeExtension theme,
    required double heading,
    required double qiblaBearing,
    required bool isFacingQibla,
    required double diff,
    required bool hasSensor,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final compassDiameter = math.min(screenWidth - 48, 310.0);
    const greenColor = Color(0xFF22C55E);

    return Center(
      child: SizedBox(
        width: compassDiameter,
        height: compassDiameter + 24, // Extra space for top triangle pointer
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer Ring Housing
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: compassDiameter,
              height: compassDiameter,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF13171C),
                border: Border.all(
                  color: isFacingQibla ? greenColor : theme.goldAccent.withValues(alpha: 0.5),
                  width: isFacingQibla ? 4.0 : 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isFacingQibla
                        ? greenColor.withValues(alpha: 0.55)
                        : theme.goldAccent.withValues(alpha: 0.2),
                    blurRadius: isFacingQibla ? 28 : 16,
                    spreadRadius: isFacingQibla ? 4 : 1,
                  ),
                ],
              ),
            ),

            // Rotating Dial: rotates by -heading * (pi / 180.0) so 'N' ALWAYS points to real North
            Transform.rotate(
              angle: -heading * (math.pi / 180.0),
              child: SizedBox(
                width: compassDiameter - 10,
                height: compassDiameter - 10,
                child: CustomPaint(
                  painter: CompassDialPainter(
                    qiblaBearing: qiblaBearing,
                    isFacingQibla: isFacingQibla,
                    theme: theme,
                  ),
                ),
              ),
            ),

            // Top Direction Arrow (Fixed at 12 o'clock, pointing inwards towards dial)
            Positioned(
              top: 0,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomPaint(
                    size: const Size(20, 16),
                    painter: _TrianglePointerPainter(
                      color: isFacingQibla ? greenColor : theme.goldAccent,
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

  /// Turn guidance banner (turn right / turn left / aligned)
  Widget _buildTurnGuidance(QuranThemeExtension theme, bool isFacingQibla, double diff) {
    if (isFacingQibla) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF22C55E).withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF22C55E).withValues(alpha: 0.4)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.stars_rounded, color: Color(0xFF22C55E), size: 18),
            SizedBox(width: 8),
            Text(
              'الاتجاه دقيق تماماً باتجاه الكعبة المشرفة',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Color(0xFF22C55E),
              ),
            ),
          ],
        ),
      );
    }

    final isTurnRight = diff > 0;
    final angleToTurn = diff.abs().round();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isTurnRight ? Icons.rotate_right_rounded : Icons.rotate_left_rounded,
            color: theme.goldAccent,
            size: 20,
          ),
          const SizedBox(width: 8),
          Text(
            isTurnRight
                ? 'أدر الهاتف يميناً بمقدار $angleToTurn°'
                : 'أدر الهاتف يساراً بمقدار $angleToTurn°',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: theme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  /// Bottom calibration hint card
  Widget _buildCalibrationCard(QuranThemeExtension theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.borderColor),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.goldAccent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.sync_rounded, color: theme.goldAccent, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'إذا كانت البوصلة غير مستقرة، قم بتحريك الهاتف في الهواء على شكل رقم (8) لمعايرة الحساس.',
              style: TextStyle(
                fontSize: 12.5,
                color: theme.textSecondary,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Fallback card when physical compass hardware is not present
  Widget _buildSensorUnavailableCard(QuranThemeExtension theme, double qiblaBearing) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.borderColor),
      ),
      child: Column(
        children: [
          Icon(Icons.explore_off_rounded, color: theme.goldAccent, size: 40),
          const SizedBox(height: 12),
          Text(
            'حساس البوصلة غير متوفر',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'زاوية القبلة لموقعك الحالي هي ${qiblaBearing.toStringAsFixed(1)}° من الشمال الحقيقي.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: theme.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// CustomPainter rendering the authentic Islamic Compass Dial
class CompassDialPainter extends CustomPainter {
  final double qiblaBearing;
  final bool isFacingQibla;
  final QuranThemeExtension theme;

  const CompassDialPainter({
    required this.qiblaBearing,
    required this.isFacingQibla,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // 1. Dark authentic disc background
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: const [
          Color(0xFF222831),
          Color(0xFF181C22),
          Color(0xFF0F1216),
        ],
        stops: const [0.0, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius - 2, bgPaint);

    // Decorative Islamic concentric guiding rings
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = const Color(0xFFD4AF37).withValues(alpha: 0.18);
    canvas.drawCircle(center, radius * 0.90, ringPaint);
    canvas.drawCircle(center, radius * 0.58, ringPaint);
    canvas.drawCircle(center, radius * 0.32, ringPaint);

    // 2. Tick marks (0° to 360°)
    for (int deg = 0; deg < 360; deg += 3) {
      final rad = deg * (math.pi / 180.0);
      final isCardinal = deg % 90 == 0;
      final isMajor = deg % 30 == 0 && !isCardinal;
      final isMedium = deg % 15 == 0 && !isMajor && !isCardinal;

      final tickLength = isCardinal ? 14.0 : (isMajor ? 11.0 : (isMedium ? 7.0 : 4.5));
      final tickWidth = isCardinal ? 2.4 : (isMajor ? 1.8 : 1.0);

      Color tickColor;
      if (deg == 0) {
        tickColor = const Color(0xFFEF4444); // Red for North
      } else if (deg == 180) {
        tickColor = const Color(0xFFF87171); // Light Red for South
      } else if (isCardinal) {
        tickColor = const Color(0xFFF3F4F6);
      } else if (isMajor) {
        tickColor = const Color(0xFFD4AF37).withValues(alpha: 0.8);
      } else {
        tickColor = Colors.white.withValues(alpha: 0.35);
      }

      final tickPaint = Paint()
        ..color = tickColor
        ..strokeWidth = tickWidth
        ..strokeCap = StrokeCap.round;

      final outerR = radius * 0.89;
      final innerR = outerR - tickLength;

      // In compass coordinates: 0° is North (top)
      // x = cx + r * sin(rad), y = cy - r * cos(rad)
      final sinVal = math.sin(rad);
      final cosVal = math.cos(rad);

      final p1 = Offset(center.dx + outerR * sinVal, center.dy - outerR * cosVal);
      final p2 = Offset(center.dx + innerR * sinVal, center.dy - innerR * cosVal);
      canvas.drawLine(p1, p2, tickPaint);
    }

    // 3. Cardinal markers:
    // 'N' in red at 0°, 'E' at 90°, 'S' at 180°, 'W' at 270°
    final markerRadius = radius * 0.72;
    _drawCardinalMarker(
      canvas: canvas,
      center: center,
      radius: markerRadius,
      degree: 0,
      latinText: 'N',
      arabicText: 'شمال',
      color: const Color(0xFFEF4444),
    );
    _drawCardinalMarker(
      canvas: canvas,
      center: center,
      radius: markerRadius,
      degree: 90,
      latinText: 'E',
      arabicText: 'شرق',
      color: const Color(0xFFE5E7EB),
    );
    _drawCardinalMarker(
      canvas: canvas,
      center: center,
      radius: markerRadius,
      degree: 180,
      latinText: 'S',
      arabicText: 'جنوب',
      color: const Color(0xFFEF4444),
    );
    _drawCardinalMarker(
      canvas: canvas,
      center: center,
      radius: markerRadius,
      degree: 270,
      latinText: 'W',
      arabicText: 'غرب',
      color: const Color(0xFFE5E7EB),
    );

    // 4. Kaaba Indicator Badge placed at qiblaBearing on the dial
    _drawKaabaBadge(
      canvas: canvas,
      center: center,
      dialRadius: radius,
      qiblaBearing: qiblaBearing,
      isFacingQibla: isFacingQibla,
    );

    // 5. Two-tone magnetic needle in center (Red arrow to North, White arrow to South)
    _drawMagneticNeedle(
      canvas: canvas,
      center: center,
      needleLength: radius * 0.44,
    );
  }

  /// Draw Cardinal marker with Latin letter and Arabic direction name
  void _drawCardinalMarker({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required double degree,
    required String latinText,
    required String arabicText,
    required Color color,
  }) {
    final rad = degree * (math.pi / 180.0);
    final pos = Offset(
      center.dx + radius * math.sin(rad),
      center.dy - radius * math.cos(rad),
    );

    final textPainter = TextPainter(
      text: TextSpan(
        children: [
          TextSpan(
            text: '$latinText\n',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: color,
              height: 1.0,
            ),
          ),
          TextSpan(
            text: arabicText,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: color.withValues(alpha: 0.85),
              height: 1.1,
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
    )..layout();

    textPainter.paint(
      canvas,
      Offset(pos.dx - textPainter.width / 2, pos.dy - textPainter.height / 2),
    );
  }

  /// Draw distinct Green/Gold Kaaba indicator badge placed at qiblaBearing
  void _drawKaabaBadge({
    required Canvas canvas,
    required Offset center,
    required double dialRadius,
    required double qiblaBearing,
    required bool isFacingQibla,
  }) {
    final qiblaRad = qiblaBearing * (math.pi / 180.0);
    final badgeRadius = dialRadius * 0.73;

    final badgeCenter = Offset(
      center.dx + badgeRadius * math.sin(qiblaRad),
      center.dy - badgeRadius * math.cos(qiblaRad),
    );

    const greenColor = Color(0xFF22C55E);
    const goldColor = Color(0xFFD4AF37);
    final activeColor = isFacingQibla ? greenColor : goldColor;

    // Outer glow when facing Qibla
    if (isFacingQibla) {
      final glowPaint = Paint()
        ..color = greenColor.withValues(alpha: 0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(badgeCenter, 22, glowPaint);
    }

    // Direction line pointing outward towards the dial perimeter
    final pointerStart = Offset(
      center.dx + (badgeRadius + 15) * math.sin(qiblaRad),
      center.dy - (badgeRadius + 15) * math.cos(qiblaRad),
    );
    final pointerEnd = Offset(
      center.dx + (dialRadius * 0.88) * math.sin(qiblaRad),
      center.dy - (dialRadius * 0.88) * math.cos(qiblaRad),
    );
    final pointerPaint = Paint()
      ..color = activeColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(pointerStart, pointerEnd, pointerPaint);

    // Badge circular base
    final badgeBgPaint = Paint()
      ..color = const Color(0xFF0F1713)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(badgeCenter, 16, badgeBgPaint);

    final badgeBorderPaint = Paint()
      ..color = activeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(badgeCenter, 16, badgeBorderPaint);

    // Kaaba Cube Vector Illustration
    const cubeWidth = 14.0;
    const cubeHeight = 15.0;
    final cubeRect = Rect.fromCenter(
      center: badgeCenter,
      width: cubeWidth,
      height: cubeHeight,
    );

    // Kaaba black cloth (Kiswa)
    final kaabaBodyPaint = Paint()
      ..color = const Color(0xFF1B1B1B)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(cubeRect, const Radius.circular(2.0)),
      kaabaBodyPaint,
    );

    // Golden Roof Border
    final goldTrimPaint = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(cubeRect.left, cubeRect.top, cubeWidth, 2.2),
      goldTrimPaint,
    );

    // Golden Kiswa Belt (Hizam)
    canvas.drawRect(
      Rect.fromLTWH(cubeRect.left, cubeRect.top + 5.0, cubeWidth, 1.8),
      goldTrimPaint,
    );

    // Golden Kaaba Door
    canvas.drawRect(
      Rect.fromLTWH(cubeRect.right - 4.5, cubeRect.top + 7.5, 3.0, 6.0),
      goldTrimPaint,
    );
  }

  /// Draw two-tone faceted magnetic needle (Red points to North 0°, White points to South 180°)
  void _drawMagneticNeedle({
    required Canvas canvas,
    required Offset center,
    required double needleLength,
  }) {
    const halfWidth = 7.0;

    // North Pointer (Red) - points to 0° (Top)
    final northLeftFacet = Path()
      ..moveTo(center.dx, center.dy - needleLength)
      ..lineTo(center.dx - halfWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    final northLeftPaint = Paint()
      ..color = const Color(0xFFEF4444)
      ..style = PaintingStyle.fill;
    canvas.drawPath(northLeftFacet, northLeftPaint);

    final northRightFacet = Path()
      ..moveTo(center.dx, center.dy - needleLength)
      ..lineTo(center.dx + halfWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    final northRightPaint = Paint()
      ..color = const Color(0xFFDC2626)
      ..style = PaintingStyle.fill;
    canvas.drawPath(northRightFacet, northRightPaint);

    // South Pointer (White / Silver) - points to 180° (Bottom)
    final southLeftFacet = Path()
      ..moveTo(center.dx, center.dy + needleLength)
      ..lineTo(center.dx - halfWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    final southLeftPaint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.fill;
    canvas.drawPath(southLeftFacet, southLeftPaint);

    final southRightFacet = Path()
      ..moveTo(center.dx, center.dy + needleLength)
      ..lineTo(center.dx + halfWidth, center.dy)
      ..lineTo(center.dx, center.dy)
      ..close();
    final southRightPaint = Paint()
      ..color = const Color(0xFFD1D5DB)
      ..style = PaintingStyle.fill;
    canvas.drawPath(southRightFacet, southRightPaint);

    // Center metallic pivot
    final pivotShadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx, center.dy + 1), 9, pivotShadowPaint);

    final pivotGoldRim = Paint()
      ..color = const Color(0xFFD4AF37)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, pivotGoldRim);

    final pivotCenter = Paint()
      ..color = const Color(0xFF1E232A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 5.5, pivotCenter);

    final pivotDot = Paint()
      ..color = const Color(0xFFFBBF24)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2.5, pivotDot);
  }

  @override
  bool shouldRepaint(covariant CompassDialPainter oldDelegate) {
    return oldDelegate.qiblaBearing != qiblaBearing ||
        oldDelegate.isFacingQibla != isFacingQibla ||
        oldDelegate.theme != theme;
  }
}

/// Downward pointing triangular pointer at 12 o'clock
class _TrianglePointerPainter extends CustomPainter {
  final Color color;

  const _TrianglePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Drop shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawPath(path, shadowPaint);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePointerPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

