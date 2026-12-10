import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:store/app.dart';
import 'package:store/core/settings_controller.dart';
import 'package:store/firebase_options.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. تشغيل Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // 2. تشغيل Supabase
  await Supabase.initialize(
    url: 'https://faxvekurthefyrajimdq.supabase.co',
    anonKey: 'sb_publishable_nXmSZa3MIcFImi2HgEMdYw_yo_e91gA',
  );

  // 3. تحميل إعدادات المستخدم المحفوظة
  await SettingsController.instance.loadSettings();

  runApp(const Store());
}