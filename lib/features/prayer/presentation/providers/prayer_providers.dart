import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/prayer/arabic_time_formatter.dart';
import '../../../../core/prayer/location_notifier.dart';
import '../../../../core/prayer/prayer_offsets_notifier.dart';
import '../../../../core/prayer/prayer_time_item.dart';
import '../../../../core/prayer/prayer_times_service.dart';

class PrayerTimesState {
  final List<PrayerTimeItem> items;
  final PrayerTimeItem? currentPrayer;
  final PrayerTimeItem? nextPrayer;
  final Duration timeRemainingToNext;

  const PrayerTimesState({
    required this.items,
    this.currentPrayer,
    this.nextPrayer,
    this.timeRemainingToNext = Duration.zero,
  });

  String get formattedCountdown {
    if (timeRemainingToNext <= Duration.zero) return '00:00:00';
    final hours = timeRemainingToNext.inHours.toString().padLeft(2, '0');
    final minutes = (timeRemainingToNext.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (timeRemainingToNext.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  /// Phrasing matching Haqibat Al-Momin
  String headerPhrasing(String cityName) {
    if (nextPrayer == null) return 'جدول مواقيت الصلاة اليومي';
    final type = nextPrayer!.type;
    switch (type) {
      case PrayerType.fajr:
        return 'موعد صلاة الصبح في $cityName';
      case PrayerType.sunrise:
        return 'موعد الشروق في $cityName';
      case PrayerType.dhuhr:
        return 'موعد صلاة الظهر في $cityName';
      case PrayerType.sunset:
        return 'موعد الغروب في $cityName';
      case PrayerType.maghrib:
        return 'موعد صلاة المغرب في $cityName';
      case PrayerType.midnight:
        return 'موعد منتصف الليل في $cityName';
      default:
        return 'الموعد القادم في $cityName';
    }
  }

  String get nextEventFormattedTime {
    if (nextPrayer == null) return '';
    return formatPrayerTime(nextPrayer!.time);
  }
}

final tickerProvider = StreamProvider.autoDispose<DateTime>((ref) {
  final controller = StreamController<DateTime>();
  final timer = Timer.periodic(const Duration(seconds: 1), (_) {
    if (!controller.isClosed) {
      controller.add(DateTime.now());
    }
  });
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });
  return controller.stream;
});

final prayerTimesStateProvider = Provider<AsyncValue<PrayerTimesState>>((ref) {
  final locationAsync = ref.watch(locationNotifierProvider);
  final offsets = ref.watch(prayerOffsetsProvider);
  final now = ref.watch(tickerProvider).value ?? DateTime.now();

  return locationAsync.whenData((location) {
    // 1. Calculate active 6 times: [fajr, sunrise, dhuhr, sunset, maghrib, midnight]
    final activeItems = PrayerTimesService.calculatePrayerTimes(
      latitude: location.latitude,
      longitude: location.longitude,
      date: now,
      offsets: offsets,
    );

    // 2. Find next upcoming item in active 6-item list
    int nextIndex = -1;
    for (int i = 0; i < activeItems.length; i++) {
      if (activeItems[i].time.isAfter(now)) {
        nextIndex = i;
        break;
      }
    }

    PrayerTimeItem? currentItem;
    PrayerTimeItem? nextItem;
    Duration timeRemaining = Duration.zero;

    if (nextIndex != -1) {
      nextItem = activeItems[nextIndex];
      timeRemaining = nextItem.time.difference(now);
      if (nextIndex > 0) {
        currentItem = activeItems[nextIndex - 1];
      } else {
        currentItem = null;
      }
    } else {
      // Past today's Midnight -> Next is tomorrow's Fajr
      final tomorrow = now.add(const Duration(days: 1));
      final activeTomorrow = PrayerTimesService.calculatePrayerTimes(
        latitude: location.latitude,
        longitude: location.longitude,
        date: tomorrow,
        offsets: offsets,
      );
      nextItem = activeTomorrow.first; // Tomorrow's Fajr
      currentItem = activeItems.last; // Today's Midnight
      timeRemaining = nextItem.time.difference(now);
    }

    final updatedItems = activeItems.map((item) {
      final isCurr = currentItem != null && item.type == currentItem.type;
      final isNxt = nextItem != null && item.type == nextItem.type;
      return item.copyWith(isCurrent: isCurr, isNext: isNxt);
    }).toList();

    return PrayerTimesState(
      items: updatedItems,
      currentPrayer: currentItem,
      nextPrayer: nextItem,
      timeRemainingToNext: timeRemaining,
    );
  });
});

final qiblaDirectionProvider = Provider<AsyncValue<double>>((ref) {
  final locationAsync = ref.watch(locationNotifierProvider);
  return locationAsync.whenData((loc) {
    return PrayerTimesService.getQiblaDirection(loc.latitude, loc.longitude);
  });
});

final compassEventProvider = StreamProvider<CompassEvent?>((ref) {
  return FlutterCompass.events ?? const Stream.empty();
});
