import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/core/notifications/notification_service.dart';
import 'package:quran_app/core/calendar/hijri_calendar_service.dart';
import 'package:quran_app/core/prayer/prayer_time_item.dart';
import 'package:quran_app/core/prayer/prayer_times_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Notification Preferences & Settings Tests', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('Default notification preferences are enabled', () async {
      final notifier = NotificationPreferencesNotifier();
      await Future.delayed(const Duration(milliseconds: 50));
      expect(notifier.state.prayersEnabled, isTrue);
      expect(notifier.state.occasionsEnabled, isTrue);
    });

    test('Updating prayer notification preference saves to SharedPreferences', () async {
      final notifier = NotificationPreferencesNotifier();
      await Future.delayed(const Duration(milliseconds: 50));

      await notifier.setPrayersEnabled(false);
      expect(notifier.state.prayersEnabled, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(NotificationService.prefPrayersEnabled), isFalse);

      await notifier.setPrayersEnabled(true);
      expect(notifier.state.prayersEnabled, isTrue);
      expect(prefs.getBool(NotificationService.prefPrayersEnabled), isTrue);
    });

    test('Updating occasions notification preference saves to SharedPreferences', () async {
      final notifier = NotificationPreferencesNotifier();
      await Future.delayed(const Duration(milliseconds: 50));

      await notifier.setOccasionsEnabled(false);
      expect(notifier.state.occasionsEnabled, isFalse);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(NotificationService.prefOccasionsEnabled), isFalse);

      await notifier.setOccasionsEnabled(true);
      expect(notifier.state.occasionsEnabled, isTrue);
      expect(prefs.getBool(NotificationService.prefOccasionsEnabled), isTrue);
    });
  });

  group('Occasions & Prayer Times Notification Rules', () {
    test('Ahl al-Bayt Occasions detect Mawlid/Celebration vs Martyrdom/Wafat correctly', () {
      // 13 Rajab: Mawlid Imam Ali (Celebration)
      const mawlidDate = HijriDate(
        year: 1446,
        month: 7,
        day: 13,
        monthName: 'رجب',
        dayName: 'الجمعة',
      );
      final mawlidOccasion = HijriCalendarService.getTodayOccasion(mawlidDate);
      expect(mawlidOccasion, isNotNull);
      expect(mawlidOccasion!.isCelebration, isTrue);
      expect(mawlidOccasion.title, contains('أمير المؤمنين'));

      // 21 Ramadan: Shahada Imam Ali (Martyrdom)
      const shahadaDate = HijriDate(
        year: 1446,
        month: 9,
        day: 21,
        monthName: 'رمضان',
        dayName: 'الجمعة',
      );
      final shahadaOccasion = HijriCalendarService.getTodayOccasion(shahadaDate);
      expect(shahadaOccasion, isNotNull);
      expect(shahadaOccasion!.isCelebration, isFalse);
      expect(shahadaOccasion.title, contains('شهادة'));
    });

    test('Prayer timetable contains Fajr, Dhuhr, and Maghrib', () {
      final times = PrayerTimesService.calculatePrayerTimes(
        latitude: 33.3152,
        longitude: 44.3661,
        date: DateTime(2026, 10, 24),
      );

      final fajr = times.where((p) => p.type == PrayerType.fajr);
      final dhuhr = times.where((p) => p.type == PrayerType.dhuhr);
      final maghrib = times.where((p) => p.type == PrayerType.maghrib);

      expect(fajr.isNotEmpty, isTrue);
      expect(dhuhr.isNotEmpty, isTrue);
      expect(maghrib.isNotEmpty, isTrue);
    });
  });
}
