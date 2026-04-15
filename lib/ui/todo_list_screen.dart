import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/todo.dart';
import '../viewmodel/todo_view_model.dart';
import 'todo_edit_sheet.dart';

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  static const _cardCycle = <Color>[
    Color(0xFFFFE5EC), // pastel pink
    Color(0xFFE6F4EA), // pastel mint
    Color(0xFFE8E7FF), // pastel lavender
    Color(0xFFFFF4D6), // pastel butter
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoViewModel>().loadTodos();
    });
  }

  Future<void> _addTodo(BuildContext context) async {
    await TodoEditSheet.show(
      context,
      onSave: (title, description, category) async {
        await context
            .read<TodoViewModel>()
            .addTodo(title: title, description: description, category: category);
      },
    );
  }

  Future<void> _editTodo(BuildContext context, Todo todo) async {
    await TodoEditSheet.show(
      context,
      initial: todo,
      onSave: (title, description, category) async {
        await context.read<TodoViewModel>().updateTodo(
              todo: todo,
              title: title,
              description: description,
              category: category,
            );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TodoViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('My Todos'),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                onPressed: vm.isLoading ? null : () => vm.loadTodos(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _addTodo(context),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          body: SafeArea(
            child: Column(
              children: [
                if (vm.errorMessage != null)
                  MaterialBanner(
                    content: Text(vm.errorMessage!),
                    actions: [
                      TextButton(
                        onPressed: vm.isLoading ? null : () => vm.loadTodos(),
                        child: const Text('Retry'),
                      ),
                      TextButton(
                        onPressed: () => context.read<TodoViewModel>().clearError(),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                Expanded(
                  child: Stack(
                    children: [
                      if (vm.todos.isEmpty && !vm.isLoading)
                        _EmptyState(onAdd: () => _addTodo(context))
                      else
                        RefreshIndicator(
                          onRefresh: () => vm.loadTodos(),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                            children: [
                              _SummaryHeader(
                                total: vm.todos.length,
                                done: vm.todos.where((t) => t.isDone).length,
                              ),
                              const SizedBox(height: 12),
                              for (final category in TodoCategory.values) ...[
                                _CategorySection(
                                  category: category,
                                  todos: vm.groupedByCategory[category] ?? const [],
                                  cardCycle: _cardCycle,
                                  onToggle: (t) =>
                                      context.read<TodoViewModel>().toggleTodo(t),
                                  onEdit: (t) => _editTodo(context, t),
                                  onDelete: (id) =>
                                      context.read<TodoViewModel>().deleteTodo(id),
                                ),
                                const SizedBox(height: 14),
                              ],
                            ],
                          ),
                        ),
                      if (vm.isLoading)
                        const Align(
                          alignment: Alignment.topCenter,
                          child: LinearProgressIndicator(minHeight: 2),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

}

class _SummaryHeader extends StatelessWidget {
  const _SummaryHeader({required this.total, required this.done});

  final int total;
  final int done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final pending = total - done;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _MetricChip(
              label: 'Total',
              value: '$total',
              color: scheme.primaryContainer,
              onColor: scheme.onPrimaryContainer,
            ),
            const SizedBox(width: 10),
            _MetricChip(
              label: 'Done',
              value: '$done',
              color: scheme.secondaryContainer,
              onColor: scheme.onSecondaryContainer,
            ),
            const SizedBox(width: 10),
            _MetricChip(
              label: 'Pending',
              value: '$pending',
              color: scheme.tertiaryContainer,
              onColor: scheme.onTertiaryContainer,
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.color,
    required this.onColor,
  });

  final String label;
  final String value;
  final Color color;
  final Color onColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: onColor.withValues(alpha: 0.85),
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: onColor,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({
    required this.category,
    required this.todos,
    required this.cardCycle,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TodoCategory category;
  final List<Todo> todos;
  final List<Color> cardCycle;
  final Future<void> Function(Todo todo) onToggle;
  final Future<void> Function(Todo todo) onEdit;
  final Future<void> Function(int id) onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              category.label,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${todos.length}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (todos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Text(
              'No ${category.label.toLowerCase()} tasks yet.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          )
        else
          Column(
            children: [
              for (var i = 0; i < todos.length; i++) ...[
                _TodoCard(
                  todo: todos[i],
                  color: cardCycle[((todos[i].id ?? i).abs()) % cardCycle.length],
                  onToggle: () => onToggle(todos[i]),
                  onEdit: () => onEdit(todos[i]),
                  onDelete: () async {
                    final id = todos[i].id;
                    if (id == null) return;
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete todo?'),
                        content: Text(
                          todos[i].title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) await onDelete(id);
                  },
                ),
                if (i != todos.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }
}

class _TodoCard extends StatelessWidget {
  const _TodoCard({
    required this.todo,
    required this.color,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Todo todo;
  final Color color;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Checkbox(
                  value: todo.isDone,
                  onChanged: (_) => onToggle(),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            decoration:
                                todo.isDone ? TextDecoration.lineThrough : null,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (todo.description == null || todo.description!.trim().isEmpty)
                          ? 'No description'
                          : todo.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Delete',
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                Icons.checklist_rounded,
                size: 44,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Nothing here yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(
              'Add a todo and keep your day light and organized.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add todo'),
            ),
          ],
        ),
      ),
    );
  }
}

