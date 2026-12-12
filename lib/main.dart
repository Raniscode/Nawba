import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/database/db_helper.dart';
import 'core/di/injection.dart';
import 'core/services/fcm_service.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/preferences_service.dart';

Future<void> main() async {
  await init_my_app();
  runApp(
    MultiBlocProvider(providers: appBlocProviders(), child: const NawbaApp()),
  );
}

/// Boots every service before the first frame (order matters).
// ignore: non_constant_identifier_names
Future<void> init_my_app() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isLinux || Platform.isWindows)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  await PreferencesService.init();
  await DBHelper.instance.database;
  await _initSupabase();
  await LocalNotificationService.init();
  try {
    await Firebase.initializeApp();
    await FcmService.init();
  } catch (_) {
    // Graceful fallback if google-services.json is not yet configured on
    // the local dev machine (or on desktop / web).
  }
  registerDependencies();
}

Future<void> _initSupabase() async {
  try {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      // The anon (publishable) key; `anonKey:` is deprecated in 2.18.
      publishableKey: SupabaseConfig.supabaseAnonKey,
    );
  } catch (e) {
    // Offline-first: repositories fall back to sqflite when Supabase fails.
    debugPrint('Supabase init skipped: $e');
  }
}
