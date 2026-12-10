import 'dart:convert';

import 'db_base_table.dart';

class DBOfflineQueueTable extends DBBaseTable {
  DBOfflineQueueTable._();
  static final DBOfflineQueueTable instance = DBOfflineQueueTable._();

  @override
  String get tableName => 'staff_offline_queue';

  Future<void> enqueueAction({
    required String actionType,
    required Map<String, dynamic> payload,
  }) async {
    final id = 'act_${DateTime.now().microsecondsSinceEpoch}';
    await insert({
      'id': id,
      'action_type': actionType,
      'payload_json': jsonEncode(payload),
      'created_at': DateTime.now().toIso8601String(),
      'synced': 0,
    });
  }

  Future<List<Map<String, dynamic>>> getPendingActions() async {
    return rawQuery(
      'SELECT * FROM $tableName WHERE synced = 0 ORDER BY created_at ASC',
    );
  }

  Future<void> markSynced(String id) async {
    await update({'synced': 1}, 'id = ?', [id]);
  }

  Future<int> getPendingCount() async {
    final rows = await rawQuery(
      'SELECT COUNT(*) as cnt FROM $tableName WHERE synced = 0',
    );
    if (rows.isEmpty) return 0;
    final val = rows.first['cnt'];
    if (val is int) return val;
    return int.tryParse(val.toString()) ?? 0;
  }
}
