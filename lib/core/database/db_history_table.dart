import '../../features/history/data/models/visit_record.dart';
import 'db_base_table.dart';

class DBHistoryTable extends DBBaseTable {
  @override
  String get tableName => 'visit_history';

  Future<List<VisitRecord>> getAllVisits() async {
    final rows = await rawQuery('SELECT * FROM $tableName ORDER BY rowid DESC');
    return rows.map(VisitRecord.fromMap).toList();
  }

  Future<void> insertVisit(VisitRecord record) async {
    await insert(record.toMap());
  }

  Future<void> seedVisits(List<VisitRecord> records) async {
    // Insert oldest first so rowid DESC displays newest at the top.
    for (final record in records.reversed) {
      await insert(record.toMap());
    }
  }

  Future<void> clearHistory() async {
    await delete('1=1', []);
  }
}
