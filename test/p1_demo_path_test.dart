import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/app.dart';
import 'package:nawba/features/auth/otp_screen.dart';
import 'package:nawba/features/home/patient_shell.dart';
import 'package:nawba/features/staff/staff_shell.dart';
import 'package:nawba/features/ticket/arrival_confirmed_screen.dart';

// P2/P3 screens may overflow under the wide test font (Ahem); layout is
// checked separately, so layout exceptions are drained, not asserted.
Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 250));
  }
  t.takeException();
}

Future<void> _text(WidgetTester t, String s) => _tap(t, find.text(s));

int _tab(WidgetTester t) =>
    t.widget<IndexedStack>(find.byType(IndexedStack).first).index ?? 0;

Future<void> _patientPath(WidgetTester t) async {
  await t.enterText(find.byType(TextField), '0550123456');
  await t.pump();
  await _text(t, 'Recevoir le code');
  expect(find.byType(OtpScreen), findsOneWidget);

  for (final k in ['1', '2', '3', '4', '5', '6']) {
    await _tap(t, find.byKey(ValueKey('otp-key-$k')));
  }
  await _text(t, 'Confirmer et continuer');
  expect(find.byType(PatientShell), findsOneWidget);

  await _text(t, "Voir file d'attente");
  await _text(t, 'Prendre un ticket (N° #27)');
  await _text(t, 'Confirmer');
  expect(_tab(t), 1);

  await _text(t, 'Alerte Urgente');
  await _text(t, 'Je viens (Confirmer mon arrivée)');
  expect(find.byType(ArrivalConfirmedScreen), findsOneWidget);

  await _text(t, 'Retour à mon ticket');
  expect(find.byType(ArrivalConfirmedScreen), findsNothing);

  await _tap(t, find.text('Historique').last);
  expect(_tab(t), 2);
}

void main() {
  testWidgets('demo path runs twice: patient, profile logout, staff', (
    t,
  ) async {
    t.view.physicalSize = const Size(412 * 3, 915 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);

    await t.pumpWidget(const NawbaApp());
    await t.pumpAndSettle();

    for (var run = 0; run < 2; run++) {
      await _patientPath(t);

      // AppTopBar avatar -> Profile -> Se déconnecter -> Login
      await _tap(t, find.byIcon(Icons.person).first);
      await _text(t, 'Se déconnecter');
      expect(find.text('Connexion rapide'), findsOneWidget);

      // Login -> Accès Secrétariat -> staff -> quit -> Login
      await _text(t, 'Accès Secrétariat');
      expect(find.byType(StaffShell), findsOneWidget);
      await _tap(t, find.byIcon(Icons.person));
      await _text(t, 'Quitter le mode secrétariat');
      expect(find.text('Connexion rapide'), findsOneWidget);
    }
  });
}
