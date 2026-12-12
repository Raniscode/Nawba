import '../../../../core/database/db_history_table.dart';
import '../models/visit_mock.dart';
import '../models/visit_record.dart';

abstract class HistoryRepo {
  Future<List<VisitRecord>> getHistory();
  Future<void> addVisit(VisitRecord record);
}

class HistoryRepoImpl implements HistoryRepo {
  final DBHistoryTable _dbTable;

  HistoryRepoImpl({DBHistoryTable? dbTable})
    : _dbTable = dbTable ?? DBHistoryTable();

  @override
  Future<List<VisitRecord>> getHistory() async {
    var rows = await _dbTable.getAllVisits();
    if (rows.isEmpty) {
      await _dbTable.seedVisits(VisitMock.all);
      rows = await _dbTable.getAllVisits();
    }
    return rows;
  }

  @override
  Future<void> addVisit(VisitRecord record) async {
    await _dbTable.insertVisit(record);
  }
}
