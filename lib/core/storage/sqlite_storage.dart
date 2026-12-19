import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../../features/home/domain/recovery_models.dart';
import 'recovery_storage.dart';

/// SQLite persistence (schemaVersion 10) with dedicated `relapses` table and
/// forced legacy theme reset to `'retro_rpg'` on upgrade.
class SqliteRecoveryStorage implements RecoveryStorage {
  static const _dbName = 'at_recovery_v10.db';
  static const _stateKey = 'recovery_state_v10';
  static const _resetKey = 'v10_theme_reset_done';
  Database? _db;

  @override
  Future<void> init() async {
    if (_db != null) return;
    final dir = await getApplicationSupportDirectory();
    final dbPath = p.join(dir.path, _dbName);
    _db = await openDatabase(
      dbPath,
      version: 10,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS kv_store (
            k TEXT PRIMARY KEY,
            v TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS relapses (
            id TEXT PRIMARY KEY,
            timestamp_utc TEXT NOT NULL,
            is_full_relapse INTEGER NOT NULL,
            triggers_json TEXT NOT NULL,
            context_device TEXT NOT NULL,
            note TEXT NOT NULL,
            streak_seconds_before INTEGER NOT NULL,
            updated_at_utc TEXT NOT NULL,
            is_deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        await db.execute('''
          CREATE TABLE IF NOT EXISTS kv_store (
            k TEXT PRIMARY KEY,
            v TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE IF NOT EXISTS relapses (
            id TEXT PRIMARY KEY,
            timestamp_utc TEXT NOT NULL,
            is_full_relapse INTEGER NOT NULL,
            triggers_json TEXT NOT NULL,
            context_device TEXT NOT NULL,
            note TEXT NOT NULL,
            streak_seconds_before INTEGER NOT NULL,
            updated_at_utc TEXT NOT NULL,
            is_deleted INTEGER NOT NULL DEFAULT 0
          )
        ''');
        if (oldVersion < 10) {
          await db.insert(
            'kv_store',
            {'k': 'theme_id', 'v': 'retro_rpg'},
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      },
    );

    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_resetKey) != true) {
        await prefs.setString('theme_id', 'retro_rpg');
        await prefs.remove('selected_theme');
        await prefs.remove('atp_theme_id');
        await prefs.setBool(_resetKey, true);
      }
    } catch (_) {}
  }

  Database get _requireDb {
    final db = _db;
    if (db == null) throw StateError('SqliteRecoveryStorage not initialized');
    return db;
  }

  @override
  Future<RecoveryState?> loadState() async {
    final raw = await getMeta(_stateKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final state = RecoveryState.fromJson(decoded);
      final rows = await _requireDb.query('relapses', orderBy: 'timestamp_utc DESC');
      if (rows.isEmpty) return state;
      final relapses = rows.map((row) {
        final rawTriggers = jsonDecode(row['triggers_json'] as String) as List<dynamic>;
        return RelapseRecord(
          id: row['id'] as String,
          timestampUtc: DateTime.parse(row['timestamp_utc'] as String).toUtc(),
          isFullRelapse: (row['is_full_relapse'] as int) == 1,
          triggers: rawTriggers.map((e) => e.toString()).toList(),
          contextDevice: row['context_device'] as String,
          note: row['note'] as String,
          streakSecondsBeforeRelapse: row['streak_seconds_before'] as int,
          updatedAtUtc: DateTime.parse(row['updated_at_utc'] as String).toUtc(),
          isDeleted: (row['is_deleted'] as int) == 1,
        );
      }).toList();
      return state.copyWith(relapses: relapses);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveState(RecoveryState state) async {
    final db = _requireDb;
    await db.transaction((txn) async {
      await txn.insert(
        'kv_store',
        {'k': _stateKey, 'v': jsonEncode(state.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      await txn.insert(
        'kv_store',
        {'k': 'theme_id', 'v': state.themeId},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      for (final r in state.relapses) {
        await txn.insert(
          'relapses',
          {
            'id': r.id,
            'timestamp_utc': r.timestampUtc.toUtc().toIso8601String(),
            'is_full_relapse': r.isFullRelapse ? 1 : 0,
            'triggers_json': jsonEncode(r.triggers),
            'context_device': r.contextDevice,
            'note': r.note,
            'streak_seconds_before': r.streakSecondsBeforeRelapse,
            'updated_at_utc': r.updatedAtUtc.toUtc().toIso8601String(),
            'is_deleted': r.isDeleted ? 1 : 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<String?> getMeta(String key) async {
    final rows = await _requireDb.query(
      'kv_store',
      columns: ['v'],
      where: 'k = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['v'] as String?;
  }

  @override
  Future<void> setMeta(String key, String? value) async {
    if (value == null) {
      await _requireDb.delete('kv_store', where: 'k = ?', whereArgs: [key]);
    } else {
      await _requireDb.insert(
        'kv_store',
        {'k': key, 'v': value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }
}
