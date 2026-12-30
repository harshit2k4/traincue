import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class CacheEntry {
  const CacheEntry(this.data, this.savedAt);

  final Object? data;
  final DateTime savedAt;
}

abstract interface class CacheStore {
  Future<CacheEntry?> read(String key);
  Future<void> write(String key, Object? data);
  Future<void> clear();
}

class SqliteCacheStore implements CacheStore {
  SqliteCacheStore._(this._db);

  final Database _db;

  static Future<SqliteCacheStore> open() async {
    final db = await openDatabase(
      p.join(await getDatabasesPath(), 'traincue_cache.db'),
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE cache(key TEXT PRIMARY KEY, body TEXT NOT NULL, saved_at INTEGER NOT NULL)',
      ),
    );
    return SqliteCacheStore._(db);
  }

  @override
  Future<CacheEntry?> read(String key) async {
    final rows = await _db.query('cache', where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    try {
      return CacheEntry(
        jsonDecode(rows.first['body'] as String),
        DateTime.fromMillisecondsSinceEpoch(rows.first['saved_at'] as int),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> write(String key, Object? data) => _db.insert(
        'cache',
        {
          'key': key,
          'body': jsonEncode(data),
          'saved_at': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

  @override
  Future<void> clear() => _db.delete('cache');
}
