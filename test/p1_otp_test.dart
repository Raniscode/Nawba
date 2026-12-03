import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/app.dart';
import 'package:nawba/core/routes.dart';
import 'package:nawba/features/home/patient_shell.dart';

ElevatedButton _confirmButton(WidgetTester tester) =>
    tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Confirmer et continuer'),
        matching: find.byType(ElevatedButton),
      ),
    );

Future<void> _openOtp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 1920); // 360x640
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const NawbaApp());
  await tester.pumpAndSettle();
  final nav = tester.state<NavigatorState>(find.byType(Navigator));
  nav.pushNamed(Routes.otp, arguments: '0550123456');
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey('otp-key-$key'));
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pump();
}

String _boxText(WidgetTester tester, int i) {
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byKey(ValueKey('otp-box-$i')),
      matching: find.byType(Text),
    ),
  );
  return text.data ?? '';
}

void main() {
  testWidgets('shows the phone and no overflow on 360x640', (tester) async {
    await _openOtp(tester);
    expect(find.text('Code de vérification'), findsOneWidget);
    expect(find.textContaining('+213 550 12 34 56'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keypad fills boxes, backspace, 7th digit ignored, confirm', (
    tester,
  ) async {
    await _openOtp(tester);
    expect(_confirmButton(tester).onPressed, isNull);

    for (final d in ['1', '2', '3']) {
      await _key(tester, d);
    }
    expect(_boxText(tester, 0), '1');
    expect(_boxText(tester, 2), '3');
    expect(_boxText(tester, 3), '');

    await _key(tester, '<');
    expect(_boxText(tester, 2), '');

    for (final d in ['3', '4', '5', '6']) {
      await _key(tester, d);
    }
    expect(_confirmButton(tester).onPressed, isNotNull);

    await _key(tester, '9'); // 7th digit
    expect(_boxText(tester, 5), '6');

    await tester.ensureVisible(find.text('Confirmer et continuer'));
    await tester.tap(find.text('Confirmer et continuer'));
    await tester.pumpAndSettle();
    expect(find.byType(PatientShell), findsOneWidget);
  });

  testWidgets('resend countdown, then leaving the screen throws nothing', (
    tester,
  ) async {
    await _openOtp(tester);
    await tester.tap(find.text('Renvoyer un nouveau code par SMS'));
    await tester.pump();
    expect(find.text('Nouveau code envoyé'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Renvoyer dans 0:27'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 40));
    expect(tester.takeException(), isNull);
  });
}
