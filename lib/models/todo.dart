enum TodoCategory {
  work('Work'),
  personal('Personal'),
  wishlist('Wishlist'),
  birthday('Birthday');

  const TodoCategory(this.label);
  final String label;

  static TodoCategory fromLabel(String? value) {
    final v = (value ?? '').trim().toLowerCase();
    for (final c in TodoCategory.values) {
      if (c.label.toLowerCase() == v) return c;
    }
    return TodoCategory.personal;
  }
}

class Todo {
  const Todo({
    this.id,
    required this.title,
    this.description,
    required this.category,
    required this.isDone,
    required this.createdAt,
  });

  final int? id;
  final String title;
  final String? description;
  final TodoCategory category;
  final bool isDone;
  final DateTime createdAt;

  Todo copyWith({
    int? id,
    String? title,
    String? description,
    TodoCategory? category,
    bool? isDone,
    DateTime? createdAt,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      isDone: isDone ?? this.isDone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return <String, Object?>{
      'id': id,
      'title': title,
      'description': description,
      'category': category.label,
      'is_done': isDone ? 1 : 0,
      'created_at': createdAt.toIso8601String(),
    };
  }

  static Todo fromMap(Map<String, Object?> map) {
    return Todo(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      category: TodoCategory.fromLabel(map['category'] as String?),
      isDone: (map['is_done'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

