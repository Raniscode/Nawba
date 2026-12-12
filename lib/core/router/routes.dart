/// Named routes of the app (resolved in `NawbaApp.onGenerateRoute`).
class Routes {
  Routes._();

  static const login = '/login';
  static const otp = '/otp'; // arguments: String phone
  static const home = '/home'; // PatientShell, 3 tabs
  static const clinicDetail = '/clinic'; // arguments: Clinic
  static const qrScan = '/qr'; // QrScanScreen
  static const arrival = '/arrival'; // ArrivalConfirmedScreen (P2)
  static const profile = '/profile'; // ProfileScreen (P2)
  static const staff = '/staff'; // StaffShell (P3)
}
