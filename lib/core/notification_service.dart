import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  static Future<void> initAndSaveToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await messaging.getToken();
      final userId = Supabase.instance.client.auth.currentUser?.id;

      if (token != null && userId != null) {
        await Supabase.instance.client
            .from('profiles')
            .update({'fcm_token': token}).eq('id', userId);
      }

      // الاستماع للإشعارات والتطبيق مفتوح (Foreground)
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('New Notification: ${message.notification?.title}');
      });
    } catch (e) {
      // لو لسه Firebase مش مربوط بالكامل مش هيوقف التطبيق
      debugPrint('FCM Init Skipped/Error: $e');
    }
  }
}