import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../constants/app_constants.dart';

/// Singleton sqflite manager for `nawba.db` (version 1).
///
/// `_onCreate` creates ALL tables of the team (section 3.2 of the task book),
/// so P2 and P3 never need to edit this file.
class DBHelper {
  DBHelper._();

  static final DBHelper instance = DBHelper._();

  Database? _database;

  /// Tests set this to [inMemoryDatabasePath] to get an isolated database.
  @visibleForTesting
  static String? pathOverride;

  Future<Database> get database async {
    return _database ??= await _open();
  }

  Future<Database> _open() async {
    final path =
        pathOverride ?? join(await getDatabasesPath(), AppConstants.dbName);
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch()
      ..execute(_clinicsTable)
      ..execute(_activeTicketsTable)
      ..execute(_visitHistoryTable)
      ..execute(_staffOfflineQueueTable);
    await batch.commit(noResult: true);
  }

  /// Closes the connection (used by tests between runs).
  @visibleForTesting
  Future<void> close() async {
    await _database?.close();
    _database = null;
  }

  // P1
  static const _clinicsTable = '''
CREATE TABLE clinics (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  specialty TEXT NOT NULL,
  address TEXT NOT NULL,
  phone TEXT NOT NULL,
  latitude REAL NOT NULL,
  longitude REAL NOT NULL,
  status TEXT NOT NULL,
  waiting INTEGER NOT NULL,
  eta TEXT NOT NULL,
  updated TEXT NOT NULL,
  category TEXT NOT NULL,
  is_paused INTEGER NOT NULL,
  pause_note TEXT
)''';

  // P2
  static const _activeTicketsTable = '''
CREATE TABLE active_tickets (
  id TEXT PRIMARY KEY,
  clinic_id TEXT NOT NULL,
  clinic_name TEXT NOT NULL,
  specialty TEXT NOT NULL,
  number TEXT NOT NULL,
  now_serving INTEGER NOT NULL,
  position INTEGER NOT NULL,
  total_in_queue INTEGER NOT NULL,
  remaining_patients INTEGER NOT NULL,
  eta_minutes INTEGER NOT NULL,
  travel_minutes INTEGER NOT NULL,
  arrival_minutes INTEGER NOT NULL,
  updated_ago TEXT NOT NULL,
  urgent_mode INTEGER NOT NULL,
  arrival_confirmed INTEGER NOT NULL
)''';

  // P2
  static const _visitHistoryTable = '''
CREATE TABLE visit_history (
  id TEXT PRIMARY KEY,
  clinic_name TEXT NOT NULL,
  specialty TEXT NOT NULL,
  visit_date TEXT NOT NULL,
  ticket_number TEXT NOT NULL,
  wait_duration_min INTEGER NOT NULL,
  status TEXT NOT NULL
)''';

  // P3
  static const _staffOfflineQueueTable = '''
CREATE TABLE staff_offline_queue (
  id TEXT PRIMARY KEY,
  action_type TEXT NOT NULL,
  payload_json TEXT NOT NULL,
  created_at TEXT NOT NULL,
  synced INTEGER NOT NULL
)''';
}
