import '../../features/ticket/data/models/active_ticket.dart';
import 'db_base_table.dart';

class DBTicketTable extends DBBaseTable {
  @override
  String get tableName => 'active_tickets';

  Future<ActiveTicket?> getActiveTicket() async {
    final rows = await rawQuery('SELECT * FROM $tableName LIMIT 1');
    if (rows.isEmpty) return null;
    return ActiveTicket.fromMap(rows.first);
  }

  Future<void> saveActiveTicket(ActiveTicket ticket) async {
    await delete('1=1', []);
    await insert(ticket.toMap());
  }

  Future<void> clearActiveTicket() async {
    await delete('1=1', []);
  }
}
