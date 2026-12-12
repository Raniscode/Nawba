import 'package:flutter_test/flutter_test.dart';
import 'package:nawba/core/database/db_clinics_table.dart';
import 'package:nawba/core/database/db_helper.dart';
import 'package:nawba/core/services/locale_cubit.dart';
import 'package:nawba/core/services/preferences_service.dart';
import 'package:nawba/features/auth/data/repositories/auth_repo.dart';
import 'package:nawba/features/clinics/data/models/clinic.dart';
import 'package:nawba/features/clinics/data/models/clinic_mock.dart';
import 'package:nawba/features/clinics/data/repositories/clinics_repo.dart';

import 'helpers/p1_harness.dart';

void main() {
  setUp(setUpP1);

  test('DBHelper creates the four tables', () async {
    final db = await DBHelper.instance.database;
    final rows = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type = 'table'",
    );
    final names = rows.map((r) => r['name']).toSet();
    expect(
      names,
      containsAll([
        'clinics',
        'active_tickets',
        'visit_history',
        'staff_offline_queue',
      ]),
    );
  });

  test('Clinic survives a sqflite round trip', () async {
    final table = DBClinicsTable();
    await table.upsertClinics(ClinicMock.all);
    await table.upsertClinics([ClinicMock.all.first]); // replace, no dup
    final back = await table.getAllClinics();
    // REPLACE re-inserts the row; the UI sorts, so order is irrelevant.
    expect(back, unorderedEquals(ClinicMock.all));
    expect(back.where((c) => c.isPaused).single.id, 'clinic_meziane');
  });

  test('Clinic JSON accepts Supabase booleans', () {
    final json = ClinicMock.all.last.toJson();
    expect(json['is_paused'], true);
    expect(Clinic.fromJson(json), ClinicMock.all.last);
  });

  test('ClinicsRepo offline: seeds the cache, then serves it', () async {
    final repo = ClinicsRepoImpl();
    final first = await repo.fetchClinics();
    expect(first.source, ClinicsSource.seed);
    expect(first.clinics, hasLength(4));

    final second = await repo.fetchClinics();
    expect(second.source, ClinicsSource.cache);
    expect(second.clinics.first.doctor, ClinicMock.benali.doctor);
  });

  test('AuthRepo validates and persists the session', () async {
    final repo = AuthRepoImpl();
    expect((await repo.sendOtp('123')).state, isFalse);
    expect((await repo.sendOtp('0550123456')).state, isTrue);
    expect((await repo.verifyOtp('0550123456', '12')).state, isFalse);
    expect((await repo.verifyOtp('0550123456', '123456')).state, isTrue);
    expect(PreferencesService.instance.getUserPhone(), '0550123456');
    await repo.logout();
    expect(PreferencesService.instance.getUserPhone(), isNull);
  });

  test('LocaleCubit persists the language', () async {
    final cubit = LocaleCubit();
    expect(cubit.state.languageCode, 'fr');
    await cubit.setLocale('ar');
    expect(cubit.state.languageCode, 'ar');
    expect(PreferencesService.instance.getLocaleCode(), 'ar');
    await cubit.close();
  });
}
