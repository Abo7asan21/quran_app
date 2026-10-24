import 'package:adhan/adhan.dart';
import 'prayer_time_item.dart';

class PrayerTimesService {
  /// Calculates Ja'fari prayer times matching Haqibat Al-Momin timetable exactly.
  /// Methods: Tehran Institute of Geophysics (Fajr 17.7°, Maghrib 4.5°).
  /// Strictly outputs the 6 timetable events:
  /// 1. صلاة الصبح (Fajr)
  /// 2. الشروق (Sunrise)
  /// 3. صلاة الظهر (Dhuhr)
  /// 4. الغروب (Astronomical Sunset: maghribAngle 0.0°)
  /// 5. صلاة المغرب (Shia Maghrib: maghribAngle 4.5°)
  /// 6. منتصف الليل (Islamic Midnight: SunnahTimes)
  static List<PrayerTimeItem> calculatePrayerTimes({
    required double latitude,
    required double longitude,
    required DateTime date,
    Map<PrayerType, int> offsets = const {},
  }) {
    final coordinates = Coordinates(latitude, longitude);

    // Tehran parameters for Shia Maghrib (4.5°) and Fajr (17.7°)
    final paramsShia = CalculationMethod.tehran.getParameters();
    paramsShia.madhab = Madhab.shafi;
    paramsShia.maghribAngle = 4.5;

    // Parameters for Astronomical Sunset (0.0°)
    final paramsSunset = CalculationMethod.tehran.getParameters();
    paramsSunset.madhab = Madhab.shafi;
    paramsSunset.maghribAngle = 0.0;

    final dateComponents = DateComponents.from(date);
    final prayerTimes = PrayerTimes(coordinates, dateComponents, paramsShia);
    final sunsetTimes = PrayerTimes(coordinates, dateComponents, paramsSunset);
    final sunnahTimes = SunnahTimes(prayerTimes);

    DateTime applyOffset(DateTime original, PrayerType type) {
      final offsetMin = offsets[type] ?? 0;
      return original.add(Duration(minutes: offsetMin));
    }

    final rawFajr = prayerTimes.fajr;
    final rawSunrise = prayerTimes.sunrise;
    final rawDhuhr = prayerTimes.dhuhr;
    final rawSunset = sunsetTimes.maghrib;
    final rawMaghrib = prayerTimes.maghrib;
    final rawMidnight = sunnahTimes.middleOfTheNight;

    return [
      PrayerTimeItem(type: PrayerType.fajr, time: applyOffset(rawFajr, PrayerType.fajr)),
      PrayerTimeItem(type: PrayerType.sunrise, time: applyOffset(rawSunrise, PrayerType.sunrise)),
      PrayerTimeItem(type: PrayerType.dhuhr, time: applyOffset(rawDhuhr, PrayerType.dhuhr)),
      PrayerTimeItem(type: PrayerType.sunset, time: applyOffset(rawSunset, PrayerType.sunset)),
      PrayerTimeItem(type: PrayerType.maghrib, time: applyOffset(rawMaghrib, PrayerType.maghrib)),
      PrayerTimeItem(type: PrayerType.midnight, time: applyOffset(rawMidnight, PrayerType.midnight)),
    ];
  }

  /// Calculates Qibla direction angle from given coordinates to Kaaba (21.4225° N, 39.8262° E).
  static double getQiblaDirection(double latitude, double longitude) {
    final coordinates = Coordinates(latitude, longitude);
    return Qibla(coordinates).direction;
  }
}
