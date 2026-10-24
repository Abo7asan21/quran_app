enum PlaybackEndpointType {
  singleAyah,
  endOfPage,
  endOfSurah,
  endOfJuz,
  endOfHizbQuarter,
  endOfQuran,
  custom,
}

extension PlaybackEndpointTypeX on PlaybackEndpointType {
  String get titleArabic {
    switch (this) {
      case PlaybackEndpointType.singleAyah:
        return 'هذه الآية فقط';
      case PlaybackEndpointType.endOfPage:
        return 'نهاية الصفحة';
      case PlaybackEndpointType.endOfSurah:
        return 'نهاية السورة';
      case PlaybackEndpointType.endOfJuz:
        return 'نهاية الجزء';
      case PlaybackEndpointType.endOfHizbQuarter:
        return 'نهاية ربع الحزب';
      case PlaybackEndpointType.endOfQuran:
        return 'ختمة القرآن الكريم (النهاية)';
      case PlaybackEndpointType.custom:
        return 'تحديد نهاية مخصصة';
    }
  }
}

class PlaybackRangeConfig {
  final PlaybackEndpointType endpointType;
  final int startSurah;
  final int startAyah;
  final int? endSurah;
  final int? endAyah;
  final int ayahRepeatCount; // 1, 2, 3, 5, 7, 10, 15, 20, 999 (unlimited)
  final int rangeRepeatCount; // 1, 2, 3, 5, 7, 10, 15, 20, 999 (unlimited)
  final double speed; // 0.5, 0.75, 1.0, 1.25, 1.5, 1.75, 2.0
  final int pauseBetweenSeconds; // 0, 1, 2, 3, 5, 10
  final int sleepTimerMinutes; // 0 (off), 5, 15, 30

  const PlaybackRangeConfig({
    this.endpointType = PlaybackEndpointType.endOfSurah,
    required this.startSurah,
    required this.startAyah,
    this.endSurah,
    this.endAyah,
    this.ayahRepeatCount = 1,
    this.rangeRepeatCount = 1,
    this.speed = 1.0,
    this.pauseBetweenSeconds = 0,
    this.sleepTimerMinutes = 0,
  });

  bool isValid() {
    if (endpointType == PlaybackEndpointType.custom) {
      if (endSurah == null || endAyah == null) return false;
      if (endSurah! < startSurah) return false;
      if (endSurah == startSurah && endAyah! < startAyah) return false;
    }
    return true;
  }

  PlaybackRangeConfig copyWith({
    PlaybackEndpointType? endpointType,
    int? startSurah,
    int? startAyah,
    int? endSurah,
    int? endAyah,
    int? ayahRepeatCount,
    int? rangeRepeatCount,
    double? speed,
    int? pauseBetweenSeconds,
    int? sleepTimerMinutes,
  }) {
    return PlaybackRangeConfig(
      endpointType: endpointType ?? this.endpointType,
      startSurah: startSurah ?? this.startSurah,
      startAyah: startAyah ?? this.startAyah,
      endSurah: endSurah ?? this.endSurah,
      endAyah: endAyah ?? this.endAyah,
      ayahRepeatCount: ayahRepeatCount ?? this.ayahRepeatCount,
      rangeRepeatCount: rangeRepeatCount ?? this.rangeRepeatCount,
      speed: speed ?? this.speed,
      pauseBetweenSeconds: pauseBetweenSeconds ?? this.pauseBetweenSeconds,
      sleepTimerMinutes: sleepTimerMinutes ?? this.sleepTimerMinutes,
    );
  }
}
