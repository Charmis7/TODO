import 'package:flutter/foundation.dart';

import '../models/todo.dart';
import '../repository/todo_repository.dart';

class TodoViewModel extends ChangeNotifier {
  TodoViewModel({TodoRepository? repository})
      : _repository = repository ?? TodoRepository();

  final TodoRepository _repository;

  final List<Todo> _todos = <Todo>[];
  List<Todo> get todos => List<Todo>.unmodifiable(_todos);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  void clearError() => _setError(null);

  Map<TodoCategory, List<Todo>> get groupedByCategory {
    final map = <TodoCategory, List<Todo>>{
      for (final c in TodoCategory.values) c: <Todo>[],
    };
    for (final t in _todos) {
      map[t.category]?.add(t);
    }
    return map;
  }

  Future<void> loadTodos({int? limit, int? offset}) async {
    _setLoading(true);
    _setError(null);
    try {
      final result = await _repository.getTodos(limit: limit, offset: offset);
      _todos
        ..clear()
        ..addAll(result);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addTodo({
    required String title,
    String? description,
    required TodoCategory category,
  }) async {
    _setError(null);
    try {
      final todo = Todo(
        title: title.trim(),
        description: (description?.trim().isEmpty ?? true)
            ? null
            : description!.trim(),
        category: category,
        isDone: false,
        createdAt: DateTime.now(),
      );
      await _repository.addTodo(todo);
      await loadTodos();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> updateTodo({
    required Todo todo,
    required String title,
    String? description,
    required TodoCategory category,
  }) async {
    _setError(null);
    try {
      final updated = todo.copyWith(
        title: title.trim(),
        description: (description?.trim().isEmpty ?? true)
            ? null
            : description!.trim(),
        category: category,
      );
      await _repository.updateTodo(updated);
      await loadTodos();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> deleteTodo(int id) async {
    _setError(null);
    try {
      await _repository.deleteTodo(id);
      await loadTodos();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<void> toggleTodo(Todo todo) async {
    final id = todo.id;
    if (id == null) return;
    _setError(null);
    try {
      await _repository.toggleStatus(id: id, isDone: !todo.isDone);
      await loadTodos();
    } catch (e) {
      _setError(e.toString());
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) return;
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    if (_errorMessage == message) return;
    _errorMessage = message;
    notifyListeners();
  }
}

