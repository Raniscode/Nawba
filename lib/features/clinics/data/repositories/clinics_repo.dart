import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/supabase_config.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/db_clinics_table.dart';
import '../models/clinic.dart';
import '../models/clinic_mock.dart';

/// Where the last [ClinicsRepo.fetchClinics] result came from.
enum ClinicsSource { remote, cache, seed }

class ClinicsResult {
  const ClinicsResult(this.clinics, this.source);

  final List<Clinic> clinics;
  final ClinicsSource source;
}

/// Clinics list, offline-first.
abstract class ClinicsRepo {
  /// Supabase first; on failure the sqflite cache; if the cache is empty the
  /// demo clinics are seeded, so the list is never empty.
  Future<ClinicsResult> fetchClinics();
}

class ClinicsRepoImpl implements ClinicsRepo {
  ClinicsRepoImpl({DBClinicsTable? table}) : _table = table ?? DBClinicsTable();

  final DBClinicsTable _table;

  @override
  Future<ClinicsResult> fetchClinics() async {
    try {
      final remote = await _fetchRemote();
      if (remote.isNotEmpty) {
        await _table.upsertClinics(remote);
        return ClinicsResult(_enrich(remote), ClinicsSource.remote);
      }
    } catch (e) {
      // SocketException, PostgrestException, timeout, not configured...
      debugPrint('ClinicsRepo: remote unavailable, using cache ($e)');
    }

    final cached = await _table.getAllClinics();
    if (cached.isNotEmpty) {
      return ClinicsResult(_enrich(cached), ClinicsSource.cache);
    }

    await _table.upsertClinics(ClinicMock.all);
    return const ClinicsResult(ClinicMock.all, ClinicsSource.seed);
  }

  Future<List<Clinic>> _fetchRemote() async {
    if (!SupabaseConfig.isConfigured) {
      throw StateError('Supabase is not configured');
    }
    final rows = await Supabase.instance.client
        .from('clinics')
        .select()
        .timeout(AppConstants.networkTimeout);
    return rows.map(Clinic.fromJson).toList();
  }

  /// Adds the display extras (doctor, hours, rating...) of known clinics.
  List<Clinic> _enrich(List<Clinic> clinics) => [
    for (final c in clinics)
      if (ClinicMock.byId(c.id) case final mock?) c.withExtrasFrom(mock) else c,
  ];
}
