import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/features/clinics/data/models/clinic_mock.dart';
import 'package:nawba/features/clinics/logic/clinic_query.dart';
import 'package:nawba/features/clinics/logic/clinics_cubit.dart';
import 'package:nawba/features/clinics/presentation/widgets/clinic_card.dart';

import 'helpers/p1_harness.dart';

/// The list is lazy (off-screen cards are not built): count via the cubit.
int _visible(WidgetTester t) => t
    .element(find.byType(ClinicCard).first)
    .read<ClinicsCubit>()
    .state
    .visibleClinics
    .length;

void main() {
  setUp(setUpP1);

  group('ClinicQuery', () {
    test('search ignores accents and case', () {
      final r = ClinicQuery.apply(ClinicMock.all, query: 'IMAGERIE SAID');
      expect(r.map((c) => c.id), ['clinic_said']);
    });

    test('category, open-now and sort', () {
      expect(
        ClinicQuery.apply(ClinicMock.all, category: 'Laboratoire').single.id,
        'clinic_el_amel',
      );
      expect(
        ClinicQuery.apply(
          ClinicMock.all,
          onlyOpen: true,
        ).any((c) => c.isPaused),
        isFalse,
      );
      final byWait = ClinicQuery.apply(
        ClinicMock.all,
        sort: ClinicSort.leastWait,
      );
      expect(byWait.first.id, 'clinic_el_amel');
    });
  });

  group('ClinicsCubit', () {
    test('loads, filters, resets and resolves QR codes', () async {
      final cubit = ClinicsCubit();
      await cubit.loadClinics();
      expect(cubit.state.visibleClinics, hasLength(4));

      cubit.setCategory('Cardiologie');
      expect(cubit.state.visibleClinics.single.id, 'clinic_meziane');
      cubit.applyFilters(onlyOpen: true, sortBy: 'topRated');
      expect(cubit.state.visibleClinics, isEmpty);
      expect(cubit.state.hasActiveFilter, isTrue);

      cubit.resetFilters();
      expect(cubit.state.visibleClinics, hasLength(4));
      expect(cubit.state.hasActiveFilter, isFalse);

      expect(cubit.findByQr('clinic_benali')?.name, 'Cabinet Dr Benali');
      expect(cubit.findByQr(' nawba://clinic/clinic_said ')?.id, 'clinic_said');
      expect(cubit.findByQr('https://example.com'), isNull);
      await cubit.close();
    });
  });

  testWidgets('clinics tab: search, chips, empty state, filter sheet', (
    t,
  ) async {
    usePhoneSize(t);
    await setUpP1(prefs: {'user_phone': '0550123456'});
    await t.pumpWidget(p1App());
    await settle(t);

    expect(find.byType(ClinicCard), findsWidgets);
    expect(_visible(t), 4);
    expect(find.text('3 cabinets actifs'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'zzz');
    await settle(t);
    expect(find.text('Aucun cabinet trouvé'), findsOneWidget);
    await tapAndSettle(t, find.text('Réinitialiser la recherche'));
    expect(_visible(t), 4);

    await tapAndSettle(t, find.text('Pédiatrie'), scroll: false);
    expect(_visible(t), 1);
    expect(find.text('Cabinet Dr Benali'), findsOneWidget);
    await tapAndSettle(t, find.text('Tous'), scroll: false);

    // Back to the top of the lazy list, where the search row lives.
    await t.drag(find.byType(ListView).first, const Offset(0, 2000));
    await settle(t);
    await tapAndSettle(t, find.byTooltip('Filtrer'));
    await tapAndSettle(t, find.text('Ouvert maintenant'));
    await tapAndSettle(t, find.text('Appliquer'));
    expect(_visible(t), 3);
    expect(find.text('Cabinet Dr Meziane'), findsNothing);

    await disposeApp(t);
  });
}
