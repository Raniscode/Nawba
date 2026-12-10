import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../constants/app_constants.dart';

/// Local (on-device) notifications, used for the urgent queue alert.
///
/// Safe on every platform: if init fails (web, desktop, tests) calls to
/// [showUrgentNotification] are ignored instead of throwing.
class LocalNotificationService {
  LocalNotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;
  static int _nextId = 0;

  static bool get isReady => _ready;

  static Future<void> init() async {
    if (_ready || kIsWeb) return;
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      );
      final ok = await _plugin.initialize(settings);
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          AppConstants.urgentChannelId,
          AppConstants.urgentChannelName,
          description: AppConstants.urgentChannelDescription,
          importance: Importance.high,
        ),
      );
      await android?.requestNotificationsPermission();
      _ready = ok ?? false;
    } catch (e) {
      debugPrint('LocalNotificationService.init skipped: $e');
      _ready = false;
    }
  }

  static Future<void> showUrgentNotification({
    required String title,
    required String body,
  }) async {
    if (!_ready) {
      debugPrint('[notification] $title — $body');
      return;
    }
    try {
      await _plugin.show(
        _nextId++,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            AppConstants.urgentChannelId,
            AppConstants.urgentChannelName,
            channelDescription: AppConstants.urgentChannelDescription,
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } catch (e) {
      debugPrint('showUrgentNotification failed: $e');
    }
  }
}
