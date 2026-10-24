import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/prayer/location_notifier.dart';
import '../providers/prayer_providers.dart';

class QiblaCompassWidget extends ConsumerWidget {
  const QiblaCompassWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.quranTheme;
    final qiblaAsync = ref.watch(qiblaDirectionProvider);
    final compassAsync = ref.watch(compassEventProvider);
    final locationAsync = ref.watch(locationNotifierProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // Header Card
          locationAsync.when(
            data: (loc) => Container(
              padding: const EdgeInsets.all(14.0),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: theme.borderColor),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_on_rounded, color: theme.goldAccent, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    loc.cityName,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: theme.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.goldAccent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${loc.latitude.toStringAsFixed(2)}°, ${loc.longitude.toStringAsFixed(2)}°',
                      style: TextStyle(fontSize: 11, color: theme.goldAccent, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),

          qiblaAsync.when(
            data: (qiblaBearing) {
              return compassAsync.when(
                data: (event) {
                  final heading = event?.heading ?? 0.0;
                  final qiblaOffset = (qiblaBearing - heading) * (math.pi / 180);
                  final isFacingQibla = (qiblaBearing - heading).abs() < 5.0 ||
                      (360 - (qiblaBearing - heading).abs()) < 5.0;

                  return Column(
                    children: [
                      const SizedBox(height: 20),
                      // Information Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isFacingQibla
                              ? Colors.green.withValues(alpha: 0.15)
                              : theme.goldAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isFacingQibla ? Colors.green : theme.goldAccent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isFacingQibla ? Icons.check_circle_rounded : Icons.explore_rounded,
                              color: isFacingQibla ? Colors.green : theme.goldAccent,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isFacingQibla
                                  ? 'أنت الآن تتجه نحو القبلة الشريفة 🕋'
                                  : 'زاوية القبلة: ${qiblaBearing.toStringAsFixed(1)}° من الشمال',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isFacingQibla ? Colors.green : theme.goldAccent,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Animated Rotating Compass Dial
                      Center(
                        child: SizedBox(
                          width: 280,
                          height: 280,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Outer Decorative Ring
                              Container(
                                width: 280,
                                height: 280,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: theme.cardColor,
                                  border: Border.all(
                                    color: isFacingQibla
                                        ? Colors.green
                                        : theme.goldAccent.withValues(alpha: 0.5),
                                    width: 4,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: theme.goldAccent.withValues(alpha: 0.15),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                              ),

                              // Rotating Compass Rose & Kaaba Pointer
                              AnimatedRotation(
                                turns: qiblaOffset / (2 * math.pi),
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Compass Dial Markings
                                    Image.asset(
                                      'assets/icon/app_icon.png',
                                      width: 120,
                                      height: 120,
                                      errorBuilder: (_, __, ___) => Icon(
                                        Icons.explore_outlined,
                                        size: 140,
                                        color: theme.goldAccent.withValues(alpha: 0.3),
                                      ),
                                    ),

                                    // North Marker
                                    const Positioned(
                                      top: 16,
                                      child: Column(
                                        children: [
                                          Text(
                                            'N',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.redAccent,
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_drop_up_rounded,
                                            color: Colors.redAccent,
                                            size: 24,
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Kaaba Indicator at top of rotated compass
                                    Positioned(
                                      top: 8,
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(
                                          color: isFacingQibla ? Colors.green : theme.goldAccent,
                                          shape: BoxShape.circle,
                                          boxShadow: const [
                                            BoxShadow(color: Colors.black26, blurRadius: 4),
                                          ],
                                        ),
                                        child: const Icon(
                                          Icons.mosque_rounded,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Center Pointer Needle
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: theme.goldAccent,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // Compass Tip Banner
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: theme.borderColor),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline_rounded, color: theme.goldAccent, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'ضع جهازك على سطح مستوٍ وقم بتدويره حتى تشير الكعبة الشريفة للأعلى.',
                                style: TextStyle(fontSize: 12, color: theme.textSecondary, height: 1.4),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (err, __) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Text(
                      'خطأ في قراءة البوصلة: $err',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, __) => Center(child: Text('خطأ في حساب القبلة: $err')),
          ),
        ],
      ),
    );
  }
}
