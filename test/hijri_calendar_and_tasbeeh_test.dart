import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/core/calendar/hijri_calendar_service.dart';

void main() {
  group('Taqweem Al-Hadee HijriCalendarService Tests', () {
    test('Calculates Hijri date from Gregorian date accurately', () {
      final date = DateTime(2026, 10, 11);
      final hijriDate = HijriCalendarService.convert(date);

      expect(hijriDate.year, greaterThanOrEqualTo(1448));
      expect(hijriDate.month, inInclusiveRange(1, 12));
      expect(hijriDate.day, inInclusiveRange(1, 30));
      expect(hijriDate.monthName, isNotEmpty);
      expect(hijriDate.dayName, isNotEmpty);
      expect(hijriDate.formatFull(), contains('هـ'));
    });

    test('Matches Taqweem Al-Hadee Bahrain baseline: 12 Oct 2026 is 30 Rabi al-Thani 1448', () {
      final date = DateTime(2026, 10, 12);
      final hijriDate = HijriCalendarService.convert(date);

      expect(hijriDate.day, equals(30));
      expect(hijriDate.month, equals(4)); // ربيع الآخر
      expect(hijriDate.monthName, equals('ربيع الآخر'));
      expect(hijriDate.year, equals(1448));
    });

    test('hijriToGregorian accurately converts Hijri date back to Gregorian', () {
      final gregDate = HijriCalendarService.hijriToGregorian(
        year: 1448,
        month: 4,
        day: 30,
      );

      expect(gregDate.year, equals(2026));
      expect(gregDate.month, equals(10));
      expect(gregDate.day, equals(12));
    });

    test('getDaysInMonth returns 29 or 30 days', () {
      final days = HijriCalendarService.getDaysInMonth(1448, 4);
      expect(days == 29 || days == 30, isTrue);
    });

    test('Ahl al-Bayt Occasions dataset contains authentic events', () {
      expect(HijriCalendarService.occasions.length, greaterThanOrEqualTo(30));

      // 10 Muharram -> Ashura
      final ashura = HijriCalendarService.occasions.firstWhere(
        (occ) => occ.month == 1 && occ.day == 10,
      );
      expect(ashura.title, contains('عاشوراء'));
      expect(ashura.isCelebration, isFalse);

      // 18 Dhu al-Hijjah -> Eid al-Ghadir
      final ghadir = HijriCalendarService.occasions.firstWhere(
        (occ) => occ.month == 12 && occ.day == 18,
      );
      expect(ghadir.title, contains('الغدير'));
      expect(ghadir.isCelebration, isTrue);

      // 20 Safar -> Arba'een
      final arbaeen = HijriCalendarService.occasions.firstWhere(
        (occ) => occ.month == 2 && occ.day == 20,
      );
      expect(arbaeen.title, contains('أربعينية'));
      expect(arbaeen.isCelebration, isFalse);
    });

    test('getOccasionsForMonth returns all occasions in the given Hijri month', () {
      final muharramOccasions = HijriCalendarService.getOccasionsForMonth(1);
      expect(muharramOccasions, isNotEmpty);
      expect(muharramOccasions.any((o) => o.title.contains('عاشوراء')), isTrue);
    });
  });
}
