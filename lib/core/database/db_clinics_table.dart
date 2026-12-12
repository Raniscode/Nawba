import 'package:sqflite/sqflite.dart';

import '../../features/clinics/data/models/clinic.dart';
import 'db_base_table.dart';

/// Offline cache of the clinics list (`clinics` table).
class DBClinicsTable extends DBBaseTable {
  @override
  String get tableName => 'clinics';

  Future<List<Clinic>> getAllClinics() async {
    final rows = await rawQuery('SELECT * FROM $tableName ORDER BY rowid ASC');
    return rows.map(Clinic.fromMap).toList();
  }

  Future<void> upsertClinics(List<Clinic> clinics) async {
    final database = await db;
    final batch = database.batch();
    for (final clinic in clinics) {
      batch.insert(
        tableName,
        clinic.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }
}
