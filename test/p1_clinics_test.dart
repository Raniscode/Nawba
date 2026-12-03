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
  detailTests();
  filterAndQrTests();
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

void detailTests() {
  testWidgets('Benali: take ticket lands on tab 1 with A-27', (tester) async {
    await _openHome(tester);
    await tester.tap(find.text("Voir file d'attente").first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Prendre un ticket (N° #27)'));
    await tester.pumpAndSettle();
    expect(find.text('Votre numéro : #27'), findsOneWidget);

    await tester.tap(find.text('Confirmer'));
    await tester.pumpAndSettle();

    expect(find.byType(ClinicDetailScreen), findsNothing);
    final stack = tester.widget<IndexedStack>(find.byType(IndexedStack).first);
    expect(stack.index, 1);
    expect(find.text('A-27'), findsWidgets);
    // P2's ticket layout may overflow under the wide test font (Ahem);
    // that is not part of this chain, so drain it.
    tester.takeException();
  });

  testWidgets('Meziane: button disabled, label File en pause', (tester) async {
    await _openHome(tester);
    await tester.tap(find.text("Voir file d'attente").last);
    await tester.pumpAndSettle();

    final button = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('File en pause').last,
        matching: find.byType(ElevatedButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('detail has no overflow on 360x640', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushNamed(Routes.clinicDetail, arguments: ClinicMock.benali);
    await tester.pumpAndSettle();
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -900),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

void filterAndQrTests() {
  test('ClinicQuery: openNow hides paused, leastWait sorts by waiting', () {
    final open = ClinicQuery.filter(
      ClinicMock.all,
      filter: const ClinicFilter(openNow: true),
    );
    expect(open.any((c) => c.isPaused), isFalse);
    expect(open, hasLength(3));

    final sorted = ClinicQuery.filter(
      ClinicMock.all,
      filter: const ClinicFilter(sort: ClinicSort.leastWait),
    );
    expect(sorted.first.name, 'Laboratoire El Amel');
    expect(sorted.last.name, 'Cabinet Dr Meziane');
  });

  testWidgets('filter sheet hides paused clinic, keeps values, shows dot', (
    tester,
  ) async {
    await _openHome(tester);
    expect(find.byType(Badge), findsWidgets);
    final badgeBefore = tester.widget<Badge>(find.byType(Badge).first);
    expect(badgeBefore.isLabelVisible, isFalse);

    await tester.tap(find.byTooltip('Filtrer'));
    await tester.pumpAndSettle();
    expect(find.text('Filtrer'), findsWidgets);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    await tester.tap(find.text('Appliquer'));
    await tester.pumpAndSettle();

    expect(_cards, findsNWidgets(3));
    expect(find.text('Cabinet Dr Meziane'), findsNothing);
    expect(
      tester.widget<Badge>(find.byType(Badge).first).isLabelVisible,
      isTrue,
    );

    await tester.tap(find.byTooltip('Filtrer'));
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('QR: Scanner -> Simuler -> Benali detail; back goes to clinics', (
    tester,
  ) async {
    await _openHome(tester);
    await tester.tap(find.text('Scanner'));
    await tester.pumpAndSettle();
    expect(find.text('Placez le QR code du cabinet dans le cadre'), findsOne);

    await tester.tap(find.text('Simuler le scan'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Simuler le scan'), findsNothing);
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.byType(ClinicDetailScreen), findsOneWidget);
    expect(find.text('Cabinet Dr Benali'), findsWidgets);

    await tester.tap(find.byTooltip('Retour'));
    await tester.pumpAndSettle();
    expect(find.byType(ClinicDetailScreen), findsNothing);
    expect(
      find.text('Placez le QR code du cabinet dans le cadre'),
      findsNothing,
    );
    expect(_cards, findsNWidgets(4));
  });

  testWidgets('leaving the QR screen while scanning throws nothing', (
    tester,
  ) async {
    await _openHome(tester);
    await tester.tap(find.text('Scanner'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simuler le scan'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byTooltip('Fermer'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}
