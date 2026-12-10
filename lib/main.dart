import 'dart:io' show Platform;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/config/supabase_config.dart';
import 'core/database/db_helper.dart';
import 'core/services/fcm_service.dart';
import 'core/services/local_notification_service.dart';
import 'core/services/locale_cubit.dart';
import 'core/services/preferences_service.dart';
import 'features/auth/data/repositories/auth_repo.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'features/clinics/data/repositories/clinics_repo.dart';
import 'features/clinics/logic/clinics_cubit.dart';
import 'features/history/data/repositories/history_repo.dart';
import 'features/history/logic/history_cubit.dart';
import 'features/home/logic/navigation_cubit.dart';
import 'features/staff/data/repositories/staff_queue_repo.dart';
import 'features/ticket/data/repositories/ticket_repo.dart';
import 'features/ticket/logic/ticket_cubit.dart';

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

/// Registers every repository once in GetIt (lazy singletons).
void registerDependencies() {
  final getIt = GetIt.I;
  void lazy<T extends Object>(T Function() factory) {
    if (!getIt.isRegistered<T>()) getIt.registerLazySingleton<T>(factory);
  }

  lazy<AuthRepo>(() => AuthRepoImpl());
  lazy<ClinicsRepo>(() => ClinicsRepoImpl());
  lazy<TicketRepo>(() => TicketRepoImpl());
  lazy<HistoryRepo>(() => HistoryRepoImpl());
  lazy<StaffQueueRepo>(() => StaffQueueRepoImpl());
}

/// Global cubits, above MaterialApp. StaffQueueCubit is provided by
/// P3's StaffShell itself (it only lives while the staff screens are open).
List<BlocProvider> appBlocProviders() => [
  BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
  BlocProvider<NavigationCubit>(create: (_) => NavigationCubit()),
  BlocProvider<AuthCubit>(create: (_) => AuthCubit()),
  BlocProvider<ClinicsCubit>(create: (_) => ClinicsCubit()..loadClinics()),
  BlocProvider<TicketCubit>(create: (_) => TicketCubit()..loadActiveTicket()),
  BlocProvider<HistoryCubit>(create: (_) => HistoryCubit()..loadHistory()),
];
