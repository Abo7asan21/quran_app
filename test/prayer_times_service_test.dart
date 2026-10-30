import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/prayer/arabic_time_formatter.dart';
import 'package:quran_app/core/prayer/prayer_time_item.dart';
import 'package:quran_app/core/prayer/prayer_times_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ArabicTimeFormatter & formatPrayerTime Tests', () {
    test('formats Morning times (0-11) with ص and Evening times (12-23) with م accurately', () {
      expect(formatPrayerTime(DateTime(2026, 10, 10, 3, 47)), equals('3:47 ص'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 5, 12)), equals('5:12 ص'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 10, 55)), equals('10:55 ص'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 11, 25)), equals('11:25 ص'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 12, 5)), equals('12:05 م'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 14, 7)), equals('2:07 م'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 16, 57)), equals('4:57 م'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 17, 44)), equals('5:44 م'));
      expect(formatPrayerTime(DateTime(2026, 10, 10, 22, 22)), equals('10:22 م'));
    });
  });

  group('Ja\'fari PrayerTimesService Tests (Haqibat Al-Momin 6-Item Timetable)', () {
    const latitude = 33.3152;
    const longitude = 44.3661;
    final testDate = DateTime(2026, 10, 10, 12, 0, 0);

    test('calculatePrayerTimes produces strictly the 6 active timetable items in order', () {
      final times = PrayerTimesService.calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: testDate,
      );

      expect(times.length, equals(6));
      expect(times[0].type, equals(PrayerType.fajr));
      expect(times[1].type, equals(PrayerType.sunrise));
      expect(times[2].type, equals(PrayerType.dhuhr));
      expect(times[3].type, equals(PrayerType.sunset));
      expect(times[4].type, equals(PrayerType.maghrib));
      expect(times[5].type, equals(PrayerType.midnight));
    });

    test('PrayerType distinguishes obligatory prayers vs astronomical events', () {
      expect(PrayerType.fajr.isPrayer, isTrue);
      expect(PrayerType.dhuhr.isPrayer, isTrue);
      expect(PrayerType.maghrib.isPrayer, isTrue);

      expect(PrayerType.sunrise.isPrayer, isFalse);
      expect(PrayerType.sunset.isPrayer, isFalse);
      expect(PrayerType.midnight.isPrayer, isFalse);
    });

    test('Sunset comes before Maghrib and Midnight follows Maghrib', () {
      final times = PrayerTimesService.calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: testDate,
      );

      final sunset = times.firstWhere((t) => t.type == PrayerType.sunset);
      final maghrib = times.firstWhere((t) => t.type == PrayerType.maghrib);
      final midnight = times.firstWhere((t) => t.type == PrayerType.midnight);

      expect(sunset.time.isBefore(maghrib.time), isTrue);
      expect(midnight.time.isAfter(maghrib.time), isTrue);
    });

    test('Manual minute offsets alter prayer times accurately', () {
      const offsets = {
        PrayerType.fajr: 5,
        PrayerType.maghrib: -3,
      };

      final baseTimes = PrayerTimesService.calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: testDate,
      );

      final calibratedTimes = PrayerTimesService.calculatePrayerTimes(
        latitude: latitude,
        longitude: longitude,
        date: testDate,
        offsets: offsets,
      );

      final baseFajr = baseTimes.firstWhere((t) => t.type == PrayerType.fajr);
      final calFajr = calibratedTimes.firstWhere((t) => t.type == PrayerType.fajr);
      expect(calFajr.time.difference(baseFajr.time).inMinutes, equals(5));

      final baseMaghrib = baseTimes.firstWhere((t) => t.type == PrayerType.maghrib);
      final calMaghrib = calibratedTimes.firstWhere((t) => t.type == PrayerType.maghrib);
      expect(calMaghrib.time.difference(baseMaghrib.time).inMinutes, equals(-3));
    });

    test('getQiblaDirection returns accurate bearing towards Mecca', () {
      final qiblaBearing = PrayerTimesService.getQiblaDirection(latitude, longitude);
      expect(qiblaBearing, isNotNull);
      expect(qiblaBearing, greaterThan(0));
      expect(qiblaBearing, lessThan(360));
    });

    test('calculateQibla matches astronomical formula for Nuwaidrat (lat: 26.13, lon: 50.60)', () {
      final nuwaidratBearing = PrayerTimesService.calculateQibla(26.13, 50.60);
      // Bearing from Nuwaidrat to Kaaba is ~246.7°
      expect(nuwaidratBearing, closeTo(246.7, 0.2));
    });

    test('Angular difference and strict alignment condition (diff.abs <= 3.0)', () {
      const qiblaBearing = 246.7;

      double computeDiff(double heading) {
        double diff = (qiblaBearing - heading + 360.0) % 360.0;
        if (diff > 180.0) diff -= 360.0;
        return diff;
      }

      // Exactly aligned
      final diffExact = computeDiff(246.7);
      expect(diffExact, equals(0.0));
      expect(diffExact.abs() <= 3.0, isTrue);

      // Within 3 degrees clockwise
      final diffClose1 = computeDiff(244.7);
      expect(diffClose1, closeTo(2.0, 0.01));
      expect(diffClose1.abs() <= 3.0, isTrue);

      // Within 3 degrees counter-clockwise
      final diffClose2 = computeDiff(249.0);
      expect(diffClose2, closeTo(-2.3, 0.01));
      expect(diffClose2.abs() <= 3.0, isTrue);

      // Boundary: 3.0 degrees
      final diffBound = computeDiff(243.7);
      expect(diffBound, closeTo(3.0, 0.01));
      expect(diffBound.abs() <= 3.0, isTrue);

      // Outside boundary: 4 degrees
      final diffOut = computeDiff(241.0);
      expect(diffOut, closeTo(5.7, 0.01));
      expect(diffOut.abs() <= 3.0, isFalse);

      // Wrap-around across 0/360
      const northBearing = 1.0;
      double computeNorthDiff(double heading) {
        double diff = (northBearing - heading + 360.0) % 360.0;
        if (diff > 180.0) diff -= 360.0;
        return diff;
      }
      final diffWrap = computeNorthDiff(359.0);
      expect(diffWrap, equals(2.0));
      expect(diffWrap.abs() <= 3.0, isTrue);
    });
  });
}
