import 'package:flutter/material.dart';

enum PrayerType {
  fajr,
  sunrise,
  dhuhr,
  sunset,
  maghrib,
  midnight,
  // Retained for compatibility
  asr,
  isha,
  imsak,
}

extension PrayerTypeX on PrayerType {
  /// Whether this event is an obligatory Prayer (صلاة) as opposed to an astronomical event.
  bool get isPrayer {
    switch (this) {
      case PrayerType.fajr:
      case PrayerType.dhuhr:
      case PrayerType.maghrib:
      case PrayerType.asr:
      case PrayerType.isha:
        return true;
      case PrayerType.sunrise:
      case PrayerType.sunset:
      case PrayerType.midnight:
      case PrayerType.imsak:
        return false;
    }
  }

  String get nameArabic {
    switch (this) {
      case PrayerType.fajr:
        return 'صلاة الصبح';
      case PrayerType.sunrise:
        return 'الشروق';
      case PrayerType.dhuhr:
        return 'صلاة الظهر';
      case PrayerType.sunset:
        return 'الغروب';
      case PrayerType.maghrib:
        return 'صلاة المغرب';
      case PrayerType.midnight:
        return 'منتصف الليل';
      case PrayerType.asr:
        return 'صلاة العصر';
      case PrayerType.isha:
        return 'صلاة العشاء';
      case PrayerType.imsak:
        return 'الإمساك';
    }
  }

  String get shortNameArabic {
    switch (this) {
      case PrayerType.fajr:
        return 'الصبح';
      case PrayerType.sunrise:
        return 'الشروق';
      case PrayerType.dhuhr:
        return 'الظهر';
      case PrayerType.sunset:
        return 'الغروب';
      case PrayerType.maghrib:
        return 'المغرب';
      case PrayerType.midnight:
        return 'منتصف الليل';
      case PrayerType.asr:
        return 'العصر';
      case PrayerType.isha:
        return 'العشاء';
      case PrayerType.imsak:
        return 'الإمساك';
    }
  }

  String get iconEmoji {
    switch (this) {
      case PrayerType.fajr:
        return '🌅';
      case PrayerType.sunrise:
        return '☀️';
      case PrayerType.dhuhr:
        return '🕛';
      case PrayerType.sunset:
        return '🌇';
      case PrayerType.maghrib:
        return '🌙';
      case PrayerType.midnight:
        return '⏳';
      case PrayerType.asr:
        return '🌤️';
      case PrayerType.isha:
        return '🌌';
      case PrayerType.imsak:
        return '🌙';
    }
  }

  IconData get iconData {
    switch (this) {
      case PrayerType.fajr:
        return Icons.wb_twilight_rounded;
      case PrayerType.sunrise:
        return Icons.wb_sunny_rounded;
      case PrayerType.dhuhr:
        return Icons.wb_sunny_outlined;
      case PrayerType.sunset:
        return Icons.wb_twilight_outlined;
      case PrayerType.maghrib:
        return Icons.nights_stay_rounded;
      case PrayerType.midnight:
        return Icons.hourglass_bottom_rounded;
      case PrayerType.asr:
        return Icons.filter_drama_rounded;
      case PrayerType.isha:
        return Icons.nightlight_round;
      case PrayerType.imsak:
        return Icons.nights_stay_outlined;
    }
  }
}

class PrayerTimeItem {
  final PrayerType type;
  final DateTime time;
  final bool isCurrent;
  final bool isNext;

  const PrayerTimeItem({
    required this.type,
    required this.time,
    this.isCurrent = false,
    this.isNext = false,
  });

  PrayerTimeItem copyWith({
    PrayerType? type,
    DateTime? time,
    bool? isCurrent,
    bool? isNext,
  }) {
    return PrayerTimeItem(
      type: type ?? this.type,
      time: time ?? this.time,
      isCurrent: isCurrent ?? this.isCurrent,
      isNext: isNext ?? this.isNext,
    );
  }
}
