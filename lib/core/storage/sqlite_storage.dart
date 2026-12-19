import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/home/domain/seed_models.dart';
import 'recovery_storage.dart';

class SqliteRecoveryStorage implements RecoveryStorage {
  Database? _db;

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dir = await getApplicationSupportDirectory();
    final dbPath = p.join(dir.path, 'at_recovery_seed_v7.db');
    _db = await openDatabase(
      dbPath,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE kv_store (k TEXT PRIMARY KEY, v TEXT NOT NULL)',
        );
      },
    );
  }

  Future<Database> _ensureDb() async {
    if (_db == null) await init();
    return _db!;
  }

  @override
  Future<SeedUserState?> loadUserState() async {
    final db = await _ensureDb();
    final rows = await db.query('kv_store', where: 'k = ?', whereArgs: ['seed_user_state']);
    if (rows.isEmpty) return null;
    try {
      final map = jsonDecode(rows.first['v'] as String) as Map<String, dynamic>;
      return SeedUserState.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveUserState(SeedUserState state) async {
    final db = await _ensureDb();
    await db.insert(
      'kv_store',
      {'k': 'seed_user_state', 'v': jsonEncode(state.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<String?> getMeta(String key) async {
    final db = await _ensureDb();
    final rows = await db.query('kv_store', where: 'k = ?', whereArgs: ['meta_$key']);
    if (rows.isEmpty) return null;
    return rows.first['v'] as String?;
  }

  @override
  Future<void> setMeta(String key, String? value) async {
    final db = await _ensureDb();
    if (value == null) {
      await db.delete('kv_store', where: 'k = ?', whereArgs: ['meta_$key']);
    } else {
      await db.insert(
        'kv_store',
        {'k': 'meta_$key', 'v': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
