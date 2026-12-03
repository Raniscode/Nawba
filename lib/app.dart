import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/otp_screen.dart';
import 'features/clinics/clinic_detail_screen.dart';
import 'features/clinics/qr_scan_screen.dart';
import 'features/home/patient_shell.dart';
import 'features/profile/profile_screen.dart';
import 'features/staff/staff_queue_service.dart';
import 'features/staff/staff_shell.dart';
import 'features/ticket/arrival_confirmed_screen.dart';
import 'features/ticket/ticket_service.dart';

/// Root widget: registers the 3 global providers once, above MaterialApp.
class NawbaApp extends StatelessWidget {
  const NawbaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
        ChangeNotifierProvider(create: (_) => TicketService()),
        ChangeNotifierProvider(create: (_) => StaffQueueService()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Nawba',
        theme: AppTheme.light(),
        initialRoute: Routes.login,
        onGenerateRoute: onGenerateRoute,
        // Start with a single route (no implicit '/' below '/login').
        onGenerateInitialRoutes: (initialRoute) => [
          onGenerateRoute(RouteSettings(name: initialRoute)),
        ],
      ),
    );
  }

  /// Maps every named route to its screen. `settings` is always forwarded so
  /// that `ModalRoute.withName` and `settings.arguments` keep working.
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
