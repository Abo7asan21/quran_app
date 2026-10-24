import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/quran_theme_extension.dart';
import '../../../../core/prayer/arabic_time_formatter.dart';
import '../../../../core/prayer/location_notifier.dart';
import '../../../../core/prayer/prayer_time_item.dart';
import '../../../../core/prayer/user_location.dart';
import '../providers/prayer_providers.dart';
import '../widgets/prayer_calibration_widget.dart';
import '../widgets/qibla_compass_widget.dart';

class PrayerTimesScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;

  const PrayerTimesScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.quranTheme;
    final locationAsync = ref.watch(locationNotifierProvider);
    final prayerStateAsync = ref.watch(prayerTimesStateProvider);

    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(
        title: const Text(
          'مواقيت الصلاة والقِبلة',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: theme.surfaceColor,
        elevation: 0,
        centerTitle: true,
        actions: [
          // City / Location Selector Menu
          PopupMenuButton<UserLocation>(
            icon: Icon(Icons.location_city_rounded, color: theme.goldAccent),
            tooltip: 'تغيير المدينة',
            onSelected: (selected) {
              if (selected.isAutoGPS) {
                ref.read(locationNotifierProvider.notifier).enableAutoGPS();
              } else {
                ref.read(locationNotifierProvider.notifier).setPresetCity(selected);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: UserLocation(
                  latitude: 0,
                  longitude: 0,
                  cityName: 'الموقع الحالي (GPS)',
                  isAutoGPS: true,
                ),
                child: Row(
                  children: [
                    Icon(Icons.my_location_rounded, color: Colors.green, size: 18),
                    SizedBox(width: 8),
                    Text('تحديد تلقائي عبر GPS'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              ...UserLocation.presetCities.map(
                (city) => PopupMenuItem(
                  value: city,
                  child: Text(city.cityName),
                ),
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.refresh_rounded, color: theme.textPrimary),
            tooltip: 'تحديث الموقع',
            onPressed: () {
              ref.read(locationNotifierProvider.notifier).refreshLocation();
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.goldAccent,
          indicatorWeight: 3.0,
          labelColor: theme.goldAccent,
          unselectedLabelColor: theme.textSecondary,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.0),
          tabs: const [
            Tab(
              icon: Icon(Icons.access_time_filled_rounded, size: 20),
              text: 'مواقيت الصلاة',
            ),
            Tab(
              icon: Icon(Icons.explore_rounded, size: 20),
              text: 'اتجاه القِبلة',
            ),
            Tab(
              icon: Icon(Icons.tune_rounded, size: 20),
              text: 'التعديل اليدوي',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Prayer Timeline List
          _buildPrayerTimelineTab(context, locationAsync, prayerStateAsync),
          // Tab 2: Interactive Qibla Compass
          const QiblaCompassWidget(),
          // Tab 3: Manual Calibration Offsets
          const PrayerCalibrationWidget(),
        ],
      ),
    );
  }

  Widget _buildPrayerTimelineTab(
    BuildContext context,
    AsyncValue<UserLocation> locationAsync,
    AsyncValue<PrayerTimesState> prayerStateAsync,
  ) {
    final theme = context.quranTheme;
    final cityName = locationAsync.value?.cityName ?? 'الموقع الحالي';

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Hero Card: Phrasing & Live Countdown
          prayerStateAsync.when(
            data: (state) {
              final next = state.nextPrayer;
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.goldAccent.withValues(alpha: 0.85),
                      theme.goldAccent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20.0),
                  boxShadow: [
                    BoxShadow(
                      color: theme.goldAccent.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                next?.type.iconData ?? Icons.mosque_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  state.headerPhrasing(cityName),
                                  style: const TextStyle(
                                    fontSize: 15.0,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (next != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              state.nextEventFormattedTime,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16.0),
                    if (next != null) ...[
                      Text(
                        state.formattedCountdown,
                        style: const TextStyle(
                          fontSize: 36.0,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2.0,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'متبقي على الموعد القادم',
                        style: TextStyle(
                          fontSize: 13.0,
                          color: Colors.white.withValues(alpha: 0.9),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
            loading: () => Container(
              height: 120,
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (err, __) => Text('خطأ في تحميل المواقيت: $err'),
          ),

          const SizedBox(height: 20.0),

          // Clean Section Title (Subtitle removed per request)
          Text(
            'جدول مواقيت الصلاة اليومي',
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: theme.textPrimary,
            ),
          ),

          const SizedBox(height: 12.0),

          // 2. Prayer List Items
          prayerStateAsync.when(
            data: (state) {
              return Column(
                children: state.items.map((item) {
                  return _buildPrayerTile(context, item);
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, __) => Text('خطأ: $err'),
          ),
        ],
      ),
    );
  }

  Widget _buildPrayerTile(BuildContext context, PrayerTimeItem item) {
    final theme = context.quranTheme;
    final timeFormatted = formatPrayerTime(item.time);

    Color backgroundColor = theme.cardColor;
    Color borderColor = theme.borderColor;
    Color textColor = theme.textPrimary;

    if (item.isCurrent) {
      backgroundColor = theme.goldAccent.withValues(alpha: 0.12);
      borderColor = theme.goldAccent;
      textColor = theme.goldAccent;
    } else if (item.isNext) {
      borderColor = theme.goldAccent.withValues(alpha: 0.5);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: borderColor, width: item.isCurrent ? 2.0 : 1.0),
        boxShadow: item.isCurrent
            ? [
                BoxShadow(
                  color: theme.goldAccent.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                )
              ]
            : null,
      ),
      child: Row(
        children: [
          Text(
            item.type.iconEmoji,
            style: const TextStyle(fontSize: 24.0),
          ),
          const SizedBox(width: 14.0),
          Expanded(
            child: Row(
              children: [
                Text(
                  item.type.nameArabic,
                  style: TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                if (item.isCurrent) ...[
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: theme.goldAccent,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      item.type.isPrayer ? 'الوقت الحالي' : 'الحدث الحالي',
                      style: const TextStyle(
                        fontSize: 10.0,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
                if (item.isNext) ...[
                  const SizedBox(width: 8.0),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 2.0),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Text(
                      item.type.isPrayer ? 'الصلاة القادمة' : 'الموعد القادم',
                      style: const TextStyle(
                        fontSize: 10.0,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            timeFormatted,
            style: TextStyle(
              fontSize: 16.0,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
