import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router/routes.dart';
import 'core/services/locale_cubit.dart';
import 'core/services/preferences_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/auth/presentation/screens/otp_screen.dart';
import 'features/clinics/presentation/screens/clinic_detail_screen.dart';
import 'features/clinics/presentation/screens/qr_scan_screen.dart';
import 'features/home/presentation/screens/patient_shell.dart';
import 'features/profile/presentation/screens/profile_screen.dart';
import 'features/staff/presentation/screens/staff_shell.dart';
import 'features/ticket/presentation/screens/arrival_confirmed_screen.dart';
import 'l10n/app_localizations.dart';

/// Root widget: rebuilds MaterialApp when [LocaleCubit] changes, so the
/// whole app switches language and text direction (FR LTR / AR RTL) live.
class NawbaApp extends StatelessWidget {
  const NawbaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) => MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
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
        onGenerateRoute: onGenerateRoute,
        // Start with a single route (no implicit '/' below the first one).
        onGenerateInitialRoutes: (initialRoute) => [
          onGenerateRoute(RouteSettings(name: initialRoute)),
        ],
      ),
    );
  }

  /// Maps every named route to its screen. `settings` is always forwarded so
  /// `ModalRoute.withName` and `settings.arguments` keep working.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final Widget page;
    switch (settings.name) {
      case Routes.login:
        page = const LoginScreen();
      case Routes.otp:
        page = const OtpScreen();
      case Routes.home:
        page = const PatientShell();
      case Routes.clinicDetail:
        page = const ClinicDetailScreen();
      case Routes.qrScan:
        page = const QrScanScreen();
      case Routes.arrival:
        page = const ArrivalConfirmedScreen();
      case Routes.profile:
        page = const ProfileScreen();
      case Routes.staff:
        page = const StaffShell();
      default:
        page = const LoginScreen();
    }
    return MaterialPageRoute<dynamic>(settings: settings, builder: (_) => page);
  }
}
