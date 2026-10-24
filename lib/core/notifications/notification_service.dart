import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../calendar/hijri_calendar_service.dart';
import '../prayer/prayer_time_item.dart';
import '../prayer/prayer_times_service.dart';
import '../prayer/user_location.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const String prayersChannelId = 'prayers_channel';
  static const String occasionsChannelId = 'occasions_channel';
  static const String broadcastChannelId = 'broadcast_channel';

  static const String prefPrayersEnabled = 'prayer_notifications_enabled';
  static const String prefOccasionsEnabled = 'occasions_notifications_enabled';

  bool _isInitialized = false;

  /// Initializes the local notifications, timezone database, FCM, and schedules alarms.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // 1. Initialize timezone database
      tz.initializeTimeZones();
      _configureLocalTimeZone();

      // 2. Initialize local notifications
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/launcher_icon');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      await _localNotifications.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          debugPrint('Notification clicked with payload: ${response.payload}');
        },
      );

      // 3. Create High-Priority Notification Channels for Android
      await _createNotificationChannels();

      // 4. Initialize Firebase Cloud Messaging (FCM)
      await _initializeFCM();

      // 5. Schedule rolling notifications based on saved preferences
      await rescheduleAll();

      _isInitialized = true;
      debugPrint('NotificationService initialized successfully.');
    } catch (e, stack) {
      debugPrint('Error initializing NotificationService: $e\n$stack');
    }
  }

  void _configureLocalTimeZone() {
    try {
      final now = DateTime.now();
      final offsetMs = now.timeZoneOffset.inMilliseconds;
      tz.Location? matched;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == offsetMs) {
          matched = loc;
          break;
        }
      }
      if (matched != null) {
        tz.setLocalLocation(matched);
      }
    } catch (e) {
      debugPrint('Error configuring local timezone: $e');
    }
  }

  Future<void> _createNotificationChannels() async {
    if (!Platform.isAndroid) return;

    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin != null) {
      // Prayers Channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          prayersChannelId,
          'مواقيت الصلاة',
          description: 'تنبيهات الأذان ومواقيت صلاة الصبح والظهر والمغرب',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

      // Ahl al-Bayt Occasions Channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          occasionsChannelId,
          'المناسبات الدينية',
          description: 'تنبيهات مواليد ووفيات وأعياد أهل البيت (عليهم السلام)',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );

      // Broadcast FCM Channel
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          broadcastChannelId,
          'تنبيهات عامة وأخبار',
          description: 'رسائل وإشعارات عامة من إدارة تطبيق آيات',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );
    }
  }

  Future<void> _initializeFCM() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // Register background handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // Request runtime notification permission via FCM
      await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      // Automatically subscribe all users to the global broadcast topic
      await messaging.subscribeToTopic('all_users');
      debugPrint('FCM: Subscribed to topic all_users');

      // Foreground message listener: show notification popup when app is open
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('FCM Foreground message received: ${message.notification?.title}');
        final notification = message.notification;
        if (notification != null) {
          _localNotifications.show(
            notification.hashCode,
            notification.title ?? 'تطبيق آيات',
            notification.body,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                broadcastChannelId,
                'تنبيهات عامة وأخبار',
                channelDescription: 'رسائل وإشعارات عامة من إدارة تطبيق آيات',
                importance: Importance.high,
                priority: Priority.high,
                playSound: true,
                enableVibration: true,
                visibility: NotificationVisibility.public,
              ),
              iOS: DarwinNotificationDetails(
                presentAlert: true,
                presentBadge: true,
                presentSound: true,
              ),
            ),
            payload: message.data['route'],
          );
        }
      });
    } catch (e) {
      debugPrint('FCM setup warning: $e');
    }
  }

  /// Helper to read location and prayer offsets from SharedPreferences
  Future<(double lat, double lng, Map<PrayerType, int> offsets, int hijriOffset)>
      _getPrayerContext() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lat = prefs.getDouble('user_lat') ?? UserLocation.defaultLocation.latitude;
      final lng = prefs.getDouble('user_lng') ?? UserLocation.defaultLocation.longitude;
      final hijriOffset = prefs.getInt('taqweem_alhadee_day_offset') ?? 0;

      final offsets = <PrayerType, int>{};
      for (final type in PrayerType.values) {
        offsets[type] = prefs.getInt('prayer_offset_${type.name}') ?? 0;
      }

      return (lat, lng, offsets, hijriOffset);
    } catch (_) {
      return (
        UserLocation.defaultLocation.latitude,
        UserLocation.defaultLocation.longitude,
        <PrayerType, int>{},
        0,
      );
    }
  }

  /// Reschedules all rolling prayer times and occasions based on preferences
  Future<void> rescheduleAll() async {
    final prefs = await SharedPreferences.getInstance();
    final prayersEnabled = prefs.getBool(prefPrayersEnabled) ?? true;
    final occasionsEnabled = prefs.getBool(prefOccasionsEnabled) ?? true;

    if (prayersEnabled) {
      await schedulePrayerTimes();
    } else {
      await cancelPrayerNotifications();
    }

    if (occasionsEnabled) {
      await scheduleOccasionNotifications();
    } else {
      await cancelOccasionNotifications();
    }
  }

  /// A. PRAYER TIMES SCHEDULER:
  /// Schedules daily rolling notifications (for next 7 days) strictly for:
  /// 1. صلاة الصبح (Fajr time) -> Title: "حان الآن موعد صلاة الصبح"
  /// 2. صلاة الظهر (Dhuhr time) -> Title: "حان الآن موعد صلاة الظهر"
  /// 3. صلاة المغرب (Maghrib time) -> Title: "حان الآن موعد صلاة المغرب"
  Future<void> schedulePrayerTimes() async {
    try {
      await cancelPrayerNotifications();

      final (lat, lng, offsets, _) = await _getPrayerContext();
      final now = DateTime.now();

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          prayersChannelId,
          'مواقيت الصلاة',
          channelDescription: 'تنبيهات الأذان ومواقيت صلاة الصبح والظهر والمغرب',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          category: AndroidNotificationCategory.alarm,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      // Rolling 7 days
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        final items = PrayerTimesService.calculatePrayerTimes(
          latitude: lat,
          longitude: lng,
          date: targetDate,
          offsets: offsets,
        );

        final targetPrayers = [
          (
            PrayerType.fajr,
            1,
            'حان الآن موعد صلاة الصبح',
            'أقم الصلاة لدلوك الشمس إلى غسق الليل وقرآن الفجر 🌅',
          ),
          (
            PrayerType.dhuhr,
            2,
            'حان الآن موعد صلاة الظهر',
            'حي على الصلاة، حي على الفلاح، تقبل الله أعمالكم 🕛',
          ),
          (
            PrayerType.maghrib,
            3,
            'حان الآن موعد صلاة المغرب',
            'حي على خير العمل، تقبل الله صلاتكم ودعاءكم 🌙',
          ),
        ];

        for (final (type, prayerId, title, body) in targetPrayers) {
          final item = items.firstWhere(
            (p) => p.type == type,
            orElse: () => PrayerTimeItem(type: type, time: targetDate),
          );

          if (item.time.isAfter(now)) {
            final notificationId = 1000 + (dayOffset * 10) + prayerId;
            final scheduledTz = tz.TZDateTime.from(item.time, tz.local);

            try {
              await _localNotifications.zonedSchedule(
                notificationId,
                title,
                body,
                scheduledTz,
                details,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
              );
            } catch (_) {
              // Fallback for devices without exact alarm permission
              await _localNotifications.zonedSchedule(
                notificationId,
                title,
                body,
                scheduledTz,
                details,
                androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
              );
            }
          }
        }
      }
      debugPrint('Scheduled rolling 7-day prayer notifications.');
    } catch (e) {
      debugPrint('Error scheduling prayer times: $e');
    }
  }

  /// Cancels all scheduled prayer notifications
  Future<void> cancelPrayerNotifications() async {
    try {
      for (int i = 1000; i < 1100; i++) {
        await _localNotifications.cancel(i);
      }
    } catch (_) {}
  }

  /// B. AHL AL-BAYT OCCASIONS SCHEDULER:
  /// Checks upcoming days in HijriCalendarService / TaqweemAlHadee.
  /// Trigger time: exactly `maghribTime.add(Duration(minutes: 20))`.
  Future<void> scheduleOccasionNotifications() async {
    try {
      await cancelOccasionNotifications();

      final (lat, lng, offsets, hijriOffset) = await _getPrayerContext();
      final now = DateTime.now();

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          occasionsChannelId,
          'المناسبات الدينية',
          channelDescription: 'تنبيهات مواليد ووفيات وأعياد أهل البيت (عليهم السلام)',
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

      // Rolling 7 days
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        final hijriDate = HijriCalendarService.convert(
          targetDate,
          offsetDays: hijriOffset,
        );

        final occ = HijriCalendarService.getTodayOccasion(hijriDate);
        if (occ != null) {
          final items = PrayerTimesService.calculatePrayerTimes(
            latitude: lat,
            longitude: lng,
            date: targetDate,
            offsets: offsets,
          );

          final maghribItem = items.firstWhere(
            (p) => p.type == PrayerType.maghrib,
            orElse: () => PrayerTimeItem(
              type: PrayerType.maghrib,
              time: DateTime(
                targetDate.year,
                targetDate.month,
                targetDate.day,
                18,
                30,
              ),
            ),
          );

          // Calculate notification trigger time: exactly maghribTime.add(Duration(minutes: 20))
          final triggerTime = maghribItem.time.add(const Duration(minutes: 20));

          if (triggerTime.isAfter(now)) {
            final notificationId = 2000 + (dayOffset * 10);
            final scheduledTz = tz.TZDateTime.from(triggerTime, tz.local);

            final String title;
            final String body;

            if (occ.isCelebration) {
              title = 'تهنئة بمناسبة مباركة 🌸';
              String name = occ.title;
              if (name.startsWith('ميلاد ')) {
                name = name.substring(6);
                body = 'نبارك لكم ذكرى ولادة $name';
              } else if (name.startsWith('ولادة ')) {
                name = name.substring(6);
                body = 'نبارك لكم ذكرى ولادة $name';
              } else {
                body = 'نبارك لكم بمناسبة ${occ.title}\n${occ.description}';
              }
            } else {
              title = 'عظم الله أجوركم 🏴';
              String name = occ.title;
              if (name.startsWith('شهادة ')) {
                name = name.substring(6);
                body = 'نعزيكم بذكرى شهادة $name\nأعظم الله أجورنا وأجوركم';
              } else if (name.startsWith('وفاة ')) {
                name = name.substring(5);
                body = 'نعزيكم بذكرى وفاة $name\nأعظم الله أجورنا وأجوركم';
              } else {
                body = 'نعزيكم بذكرى ${occ.title}\nأعظم الله أجورنا وأجوركم';
              }
            }

            try {
              await _localNotifications.zonedSchedule(
                notificationId,
                title,
                body,
                scheduledTz,
                details,
                androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
              );
            } catch (_) {
              await _localNotifications.zonedSchedule(
                notificationId,
                title,
                body,
                scheduledTz,
                details,
                androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
                uiLocalNotificationDateInterpretation:
                    UILocalNotificationDateInterpretation.absoluteTime,
              );
            }
          }
        }
      }
      debugPrint('Scheduled rolling 7-day occasion notifications.');
    } catch (e) {
      debugPrint('Error scheduling occasions: $e');
    }
  }

  /// Cancels all scheduled occasion notifications
  Future<void> cancelOccasionNotifications() async {
    try {
      for (int i = 2000; i < 2100; i++) {
        await _localNotifications.cancel(i);
      }
    } catch (_) {}
  }
}

/// Riverpod State & Notifier for User Preferences
class NotificationPreferencesState {
  final bool prayersEnabled;
  final bool occasionsEnabled;

  const NotificationPreferencesState({
    this.prayersEnabled = true,
    this.occasionsEnabled = true,
  });

  NotificationPreferencesState copyWith({
    bool? prayersEnabled,
    bool? occasionsEnabled,
  }) {
    return NotificationPreferencesState(
      prayersEnabled: prayersEnabled ?? this.prayersEnabled,
      occasionsEnabled: occasionsEnabled ?? this.occasionsEnabled,
    );
  }
}

class NotificationPreferencesNotifier
    extends StateNotifier<NotificationPreferencesState> {
  NotificationPreferencesNotifier()
      : super(const NotificationPreferencesState()) {
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final prayers = prefs.getBool(NotificationService.prefPrayersEnabled) ?? true;
    final occasions =
        prefs.getBool(NotificationService.prefOccasionsEnabled) ?? true;
    state = NotificationPreferencesState(
      prayersEnabled: prayers,
      occasionsEnabled: occasions,
    );
  }

  Future<void> setPrayersEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(NotificationService.prefPrayersEnabled, enabled);
    state = state.copyWith(prayersEnabled: enabled);

    if (enabled) {
      await NotificationService.instance.schedulePrayerTimes();
    } else {
      await NotificationService.instance.cancelPrayerNotifications();
    }
  }

  Future<void> setOccasionsEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(NotificationService.prefOccasionsEnabled, enabled);
    state = state.copyWith(occasionsEnabled: enabled);

    if (enabled) {
      await NotificationService.instance.scheduleOccasionNotifications();
    } else {
      await NotificationService.instance.cancelOccasionNotifications();
    }
  }
}

final notificationPreferencesProvider = StateNotifierProvider<
    NotificationPreferencesNotifier, NotificationPreferencesState>((ref) {
  return NotificationPreferencesNotifier();
});
