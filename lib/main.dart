import 'dart:async';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app/app.dart';
import 'core/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enforce standard system UI mode on app launch to permanently prevent
  // Android system navigation bar from overlapping bottom widgets on Samsung One UI
  await SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
  );

  await Firebase.initializeApp();

  // Request notification permission for Android 13+ (API 33+) to display lock-screen media widget
  if (Platform.isAndroid) {
    try {
      await Permission.notification.request();
    } catch (e) {
      debugPrint('Notification permission request error: $e');
    }
  }

  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.ayat.channel.audio',
    androidNotificationChannelName: 'Ayat Audio Playback',
    androidNotificationChannelDescription:
        'Media playback controls and lock screen widget',
    androidNotificationOngoing: true,
    androidShowNotificationBadge: true,
    androidNotificationIcon: 'mipmap/launcher_icon',
    androidStopForegroundOnPause: true,
    fastForwardInterval: const Duration(seconds: 10),
    rewindInterval: const Duration(seconds: 10),
    preloadArtwork: true,
  );

  // Initialize notification service asynchronously without blocking startup
  unawaited(NotificationService.instance.initialize());

  runApp(
    const ProviderScope(
      child: MishkatApp(),
    ),
  );
}
