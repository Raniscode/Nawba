import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/app.dart';
import 'package:nawba/core/routes.dart';
import 'package:nawba/features/clinics/clinic_detail_screen.dart';
import 'package:nawba/features/clinics/clinic_mock.dart';
import 'package:nawba/features/clinics/clinic_query.dart';
import 'package:nawba/features/clinics/widgets/clinic_card.dart';

Future<void> _openHome(WidgetTester tester) async {
  tester.view.physicalSize = const Size(412 * 3, 2400 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const NawbaApp());
  await tester.pumpAndSettle();
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .pushReplacementNamed(Routes.home);
  await tester.pumpAndSettle();
}

Finder get _cards => find.byType(ClinicCard);

void main() {
  group('ClinicQuery (pure)', () {
    test('normalize strips accents and case', () {
      expect(ClinicQuery.normalize(' Pédiatrie '), 'pediatrie');
    });

    test('"lab" leaves only Laboratoire El Amel', () {
      final r = ClinicQuery.filter(ClinicMock.all, query: 'lab');
      expect(r.map((c) => c.name), ['Laboratoire El Amel']);
    });

    test('accent-insensitive search', () {
      final r = ClinicQuery.filter(ClinicMock.all, query: 'pediatrie');
      expect(r.single.name, 'Cabinet Dr Benali');
    });
  });

  testWidgets('Tous + empty search shows the 4 clinics', (tester) async {
    await _openHome(tester);
    expect(_cards, findsNWidgets(4));
  });

  testWidgets('search "lab" shows one card, then empty state', (tester) async {
    await _openHome(tester);
    await tester.enterText(find.byType(TextField), 'lab');
    await tester.pumpAndSettle();
    expect(_cards, findsOneWidget);
    expect(find.text('Laboratoire El Amel'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pumpAndSettle();
    expect(_cards, findsNothing);
    expect(find.text('Aucun cabinet trouvé'), findsOneWidget);
  });

  testWidgets('chip Pédiatrie leaves Benali', (tester) async {
    await _openHome(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pédiatrie'));
    await tester.pumpAndSettle();
    expect(_cards, findsOneWidget);
    expect(find.text('Cabinet Dr Benali'), findsOneWidget);
  });

  testWidgets('a card opens the clinic detail', (tester) async {
    await _openHome(tester);
    await tester.tap(find.text("Voir file d'attente").first);
    await tester.pumpAndSettle();
    expect(find.byType(ClinicDetailScreen), findsOneWidget);
  });

  testWidgets('no overflow on 360x640', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushReplacementNamed(Routes.home);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
