import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:nawba/core/database/db_helper.dart';
import 'package:nawba/core/di/injection.dart';
import 'package:nawba/core/router/routes.dart';
import 'package:nawba/core/services/locale_cubit.dart';
import 'package:nawba/core/services/preferences_service.dart';
import 'package:nawba/core/theme/app_theme.dart';
import 'package:nawba/features/auth/presentation/screens/login_screen.dart';
import 'package:nawba/features/auth/presentation/screens/otp_screen.dart';
import 'package:nawba/features/clinics/presentation/screens/clinic_detail_screen.dart';
import 'package:nawba/features/clinics/presentation/screens/qr_scan_screen.dart';
import 'package:nawba/features/home/presentation/screens/patient_shell.dart';
import 'package:nawba/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Fresh in-memory database, mock preferences and GetIt registrations.
/// The no-isolate FFI factory completes inside the widget-test fake clock.
Future<void> setUpP1({Map<String, Object> prefs = const {}}) async {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;
  DBHelper.pathOverride = inMemoryDatabasePath;
  await DBHelper.instance.close();
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  await PreferencesService.init();
  await GetIt.I.reset();
  registerDependencies();
}

/// Same MaterialApp setup as `NawbaApp`, limited to P1's routes: app.dart
/// also imports the staff screens, which belong to P3.
Widget p1App() {
  return MultiBlocProvider(
    providers: appBlocProviders(),
    child: BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) => MaterialApp(
        theme: AppTheme.light(),
        locale: locale,
        supportedLocales: const [Locale('fr'), Locale('ar')],
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: PreferencesService.instance.getUserPhone() != null
            ? Routes.home
            : Routes.login,
        onGenerateRoute: _route,
        onGenerateInitialRoutes: (name) => [_route(RouteSettings(name: name))],
      ),
    ),
  );
}

Route<dynamic> _route(RouteSettings settings) {
  final Widget page = switch (settings.name) {
    Routes.otp => const OtpScreen(),
    Routes.home => const PatientShell(),
    Routes.clinicDetail => const ClinicDetailScreen(),
    Routes.qrScan => const QrScanScreen(),
    Routes.login => const LoginScreen(),
    _ => Scaffold(body: Text('route ${settings.name}')),
  };
  return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
}

/// Phone-sized surface.
void usePhoneSize(WidgetTester t) {
  t.view.physicalSize = const Size(412 * 3, 915 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

/// Pumps a few frames (no pumpAndSettle: spinners and timers never settle).
Future<void> settle(WidgetTester t, {int frames = 8}) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 200));
  }
}

/// Scrolls to and taps the first match. Teammates' screens can overflow
/// under the wide test font, so layout exceptions are drained.
/// [scroll]: false for on-screen items inside a horizontal list, which
/// `ensureVisible` would scroll sideways.
Future<void> tapAndSettle(
  WidgetTester t,
  Finder f, {
  bool scroll = true,
}) async {
  if (scroll) {
    await t.ensureVisible(f.first);
    await t.pump();
  }
  await t.tap(f.first);
  await settle(t);
  t.takeException();
}

/// Unmounts the app so cubits close and cancel their timers.
Future<void> disposeApp(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 1));
}
