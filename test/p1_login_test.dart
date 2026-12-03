import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/app.dart';
import 'package:nawba/features/auth/otp_screen.dart';
import 'package:nawba/features/staff/staff_shell.dart';

ElevatedButton _sendButton(WidgetTester tester) =>
    tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Recevoir le code'),
        matching: find.byType(ElevatedButton),
      ),
    );

void main() {
  testWidgets('app starts on login; button enables at 9 digits', (
    tester,
  ) async {
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();

    expect(find.text('Connexion rapide'), findsOneWidget);
    expect(_sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '05501234');
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNull, reason: '8 digits');

    await tester.enterText(find.byType(TextField), '055012345');
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNotNull, reason: '9 digits');

    await tester.enterText(find.byType(TextField), '05a50-12');
    await tester.pump();
    expect(_sendButton(tester).onPressed, isNull, reason: 'letters dropped');
  });

  testWidgets('Recevoir le code opens OTP with the phone', (tester) async {
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '0550123456');
    await tester.pump();
    await tester.ensureVisible(find.text('Recevoir le code'));
    await tester.tap(find.text('Recevoir le code'));
    await tester.pumpAndSettle();

    expect(find.byType(OtpScreen), findsOneWidget);
  });

  testWidgets('Accès Secrétariat opens the staff shell', (tester) async {
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Accès Secrétariat'));
    await tester.tap(find.text('Accès Secrétariat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(StaffShell), findsOneWidget);
  });

  testWidgets('no overflow on a 360x640 phone with the keyboard open', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.view.viewInsets = const FakeViewPadding(bottom: 260 * 3);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '0550123456');
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
