import 'package:sqflite/sqflite.dart';

import 'db_helper.dart';

/// Base class of every sqflite table: subclasses only declare [tableName].
abstract class DBBaseTable {
  String get tableName;

  Future<Database> get db async => DBHelper.instance.database;

  Future<List<Map<String, Object?>>> rawQuery(
    String sql, [
    List<Object?>? args,
  ]) async {
    final database = await db;
    return database.rawQuery(sql, args);
  }

  Future<int> insert(Map<String, dynamic> values) async {
    final database = await db;
    return database.insert(
      tableName,
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> update(
    Map<String, dynamic> values,
    String where,
    List<Object?> whereArgs,
  ) async {
    final database = await db;
    return database.update(
      tableName,
      values,
      where: where,
      whereArgs: whereArgs,
    );
  }

  Future<int> delete(String where, List<Object?> whereArgs) async {
    final database = await db;
    return database.delete(tableName, where: where, whereArgs: whereArgs);
  }
}
