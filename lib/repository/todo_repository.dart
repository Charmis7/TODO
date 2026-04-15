import 'package:sqflite/sqflite.dart';

import '../data/database_helper.dart';
import '../models/todo.dart';

class TodoRepository {//talk to db
  TodoRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  final DatabaseHelper _dbHelper;

  Future<int> addTodo(Todo todo) async {
    final db = await _dbHelper.database;
    final map = todo.toMap()..remove('id');
    return db.insert(
      'todos',
      map,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  Future<List<Todo>> getTodos({int? limit, int? offset}) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'todos',
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
      offset: offset,
    );
    return rows.map(Todo.fromMap).toList(growable: false);
  }

  Future<int> updateTodo(Todo todo) async {
    final id = todo.id;
    if (id == null) throw ArgumentError('Todo.id is required for update');
    final db = await _dbHelper.database;
    final map = todo.toMap()..remove('id');
    return db.update(
      'todos',
      map,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<int> deleteTodo(int id) async {
    final db = await _dbHelper.database;
    return db.delete(
      'todos',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<int> toggleStatus({required int id, required bool isDone}) async {
    final db = await _dbHelper.database;
    return db.update(
      'todos',
      <String, Object?>{'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }
}

