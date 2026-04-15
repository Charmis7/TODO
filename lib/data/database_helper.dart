import 'dart:async';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();//singleton

  static const String _dbName = 'todo.db';
  static const int _dbVersion = 2;//add the cat like personal,work,whishlist,bd

  Database? _database;

  Future<Database> get database async { // DB is created only when needed,reused, improve per and avoid reopening db
    final existing = _database;
    if (existing != null) return existing;
    final db = await _open();
    _database = db;
    return db;
  }

  Future<Database> _open() async {
    final dbDir = await getDatabasesPath();
    final path = p.join(dbDir, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await _createV1(db);
      },
      onOpen: (db) async {
        // SQLite does not enforce FKs unless enabled per-connection.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onUpgrade: (db, oldVersion, newVersion) async {//migration
        await _migrate(db, oldVersion: oldVersion, newVersion: newVersion);
      },
    );
  }

  Future<void> _createV1(DatabaseExecutor db) async {
    await db.execute('''
CREATE TABLE todos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT NULL,
  category TEXT NOT NULL DEFAULT 'Personal',
  is_done INTEGER DEFAULT 0,
  created_at TEXT NOT NULL
)
''');

    await db.execute('CREATE INDEX idx_todos_created_at ON todos(created_at)');
    await db.execute('CREATE INDEX idx_todos_is_done ON todos(is_done)');
    await db.execute('CREATE INDEX idx_todos_category ON todos(category)');
  }

  Future<void> _migrate(
    Database db, {
    required int oldVersion,
    required int newVersion,
  }) async {
    if (oldVersion >= newVersion) return;

    await db.transaction((txn) async {//transaction
      if (oldVersion < 1) {
        await _createV1(txn);
      }

      if (oldVersion < 2) {
        final hasCategory = await _columnExists(txn, 'todos', 'category');//_columnExists() amke safer mig and avoid dup column

        if (!hasCategory) {
          await txn.execute(
            "ALTER TABLE todos ADD COLUMN category TEXT NOT NULL DEFAULT 'Personal'",
          );
        }

        await txn.execute(
          'CREATE INDEX IF NOT EXISTS idx_todos_category ON todos(category)',
        );
      }
    });
  }

  Future<bool> _columnExists(
    DatabaseExecutor db,
    String table,
    String column,
  ) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    for (final row in rows) {
      if ((row['name'] as String?) == column) return true;
    }
    return false;
  }
}

