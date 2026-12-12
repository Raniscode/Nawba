import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/core/services/preferences_service.dart';
import 'package:nawba/features/auth/presentation/screens/login_screen.dart';
import 'package:nawba/features/auth/presentation/screens/otp_screen.dart';
import 'package:nawba/features/clinics/presentation/screens/clinic_detail_screen.dart';
import 'package:nawba/features/clinics/presentation/screens/qr_scan_screen.dart';
import 'package:nawba/features/home/logic/navigation_cubit.dart';
import 'package:nawba/features/home/presentation/screens/patient_shell.dart';
import 'package:nawba/features/ticket/logic/ticket_cubit.dart';

import 'helpers/p1_harness.dart';

int _tab(WidgetTester t) =>
    t.element(find.byType(PatientShell)).read<NavigationCubit>().state;

void main() {
  testWidgets('login -> OTP -> clinics -> detail -> take ticket', (t) async {
    usePhoneSize(t);
    await setUpP1();
    await t.pumpWidget(p1App());
    await settle(t);
    expect(find.byType(LoginScreen), findsOneWidget);

    // Too short: button stays disabled.
    await t.enterText(find.byType(TextField), '0550');
    await settle(t);
    await tapAndSettle(t, find.text('Recevoir le code'));
    expect(find.byType(OtpScreen), findsNothing);

    await t.enterText(find.byType(TextField), '0550123456');
    await settle(t);
    await tapAndSettle(t, find.text('Recevoir le code'));
    expect(find.byType(OtpScreen), findsOneWidget);
    expect(find.textContaining('550 12 34 56'), findsWidgets);

    for (final k in ['1', '2', '3', '4', '5', '6']) {
      await tapAndSettle(t, find.byKey(ValueKey('otp-key-$k')));
    }
    await tapAndSettle(t, find.text('Confirmer et continuer'));
    expect(find.byType(PatientShell), findsOneWidget);
    expect(find.byType(OtpScreen), findsNothing);
    expect(PreferencesService.instance.getUserPhone(), '0550123456');
    expect(_tab(t), 0);

    await tapAndSettle(t, find.text("Voir file d'attente"));
    expect(find.byType(ClinicDetailScreen), findsOneWidget);
    expect(find.text('Cabinet Dr Benali'), findsWidgets);

    await tapAndSettle(t, find.text('Prendre un ticket (N° #27)'));
    expect(find.text('Votre numéro : #27'), findsOneWidget);
    await tapAndSettle(t, find.text('Confirmer'));

    expect(find.byType(ClinicDetailScreen), findsNothing);
    expect(_tab(t), 1);
    final ticket = t
        .element(find.byType(PatientShell))
        .read<TicketCubit>()
        .state
        .ticket;
    expect(ticket?.clinicId, 'clinic_benali');

    await disposeApp(t);
  });

  testWidgets('saved session opens home; QR fallback opens Benali', (t) async {
    usePhoneSize(t);
    await setUpP1(prefs: {'user_phone': '0550123456'});
    await t.pumpWidget(p1App());
    await settle(t);
    expect(find.byType(PatientShell), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);

    await tapAndSettle(t, find.text('Scanner'));
    expect(find.byType(QrScanScreen), findsOneWidget);
    await tapAndSettle(t, find.text('Simuler le scan'));
    await settle(t); // 1.5 s simulated scan + route transition
    expect(find.byType(QrScanScreen), findsNothing);
    expect(find.byType(ClinicDetailScreen), findsOneWidget);
    expect(find.text('Cabinet Dr Benali'), findsWidgets);

    await disposeApp(t);
  });

  testWidgets('Arabic locale renders right-to-left', (t) async {
    usePhoneSize(t);
    await setUpP1(prefs: {'user_phone': '0550123456', 'locale_code': 'ar'});
    await t.pumpWidget(p1App());
    await settle(t);

    expect(find.text('العيادات'), findsWidgets);
    final dir = Directionality.of(t.element(find.byType(PatientShell)));
    expect(dir, TextDirection.rtl);

    await disposeApp(t);
  });
}
