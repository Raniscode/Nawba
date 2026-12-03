import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/app.dart';
import 'package:nawba/core/routes.dart';
import 'package:nawba/core/state/app_state.dart';
import 'package:nawba/features/clinics/clinics_screen.dart';
import 'package:nawba/features/history/history_screen.dart';
import 'package:nawba/features/ticket/my_ticket_screen.dart';
import 'package:provider/provider.dart';

int _visibleIndex(WidgetTester tester) =>
    tester.widget<IndexedStack>(find.byType(IndexedStack).first).index ?? 0;

void main() {
  testWidgets('bottom nav switches the 3 tabs; setTab drives it', (
    tester,
  ) async {
    await tester.pumpWidget(const NawbaApp());
    await tester.pumpAndSettle();
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .pushReplacementNamed(Routes.home);
    await tester.pumpAndSettle();

    expect(find.byType(ClinicsScreen), findsOneWidget);
    expect(find.byType(MyTicketScreen, skipOffstage: false), findsOneWidget);
    expect(find.byType(HistoryScreen, skipOffstage: false), findsOneWidget);
    expect(_visibleIndex(tester), 0);

    await tester.tap(find.text('Historique').last);
    await tester.pumpAndSettle();
    expect(_visibleIndex(tester), 2);

    await tester.tap(find.text('Cliniques').last);
    await tester.pumpAndSettle();
    expect(_visibleIndex(tester), 0);

    final context = tester.element(find.byType(ClinicsScreen));
    context.read<AppState>().setTab(1);
    await tester.pumpAndSettle();
    expect(_visibleIndex(tester), 1);
    expect(tester.takeException(), isNull);
  });
}
