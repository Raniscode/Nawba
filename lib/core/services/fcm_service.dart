import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'local_notification_service.dart';
import 'preferences_service.dart';

/// Firebase Cloud Messaging: permission, token, foreground messages.
///
/// Requires `Firebase.initializeApp()` to have succeeded first.
class FcmService {
  FcmService._();

  static Future<void> init() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();

    try {
      final token = await messaging.getToken();
      if (token != null) {
        await PreferencesService.instance.setFcmToken(token);
      }
    } catch (e) {
      // Emulators without Google Play Services: keep running without token.
      debugPrint('FCM token unavailable: $e');
    }

    FirebaseMessaging.onMessage.listen((message) {
      final notification = message.notification;
      LocalNotificationService.showUrgentNotification(
        title: notification?.title ?? 'Nawba',
        body: notification?.body ?? '',
      );
    });
  }
}
