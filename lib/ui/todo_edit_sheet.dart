import 'package:flutter/material.dart';

import '../models/todo.dart';

class TodoEditSheet extends StatefulWidget {
  const TodoEditSheet({
    super.key,
    this.initial,
    required this.onSave,
  });

  final Todo? initial;
  final Future<void> Function(
    String title,
    String? description,
    TodoCategory category,
  ) onSave;

  static Future<void> show(
    BuildContext context, {
    Todo? initial,
    required Future<void> Function(
      String title,
      String? description,
      TodoCategory category,
    ) onSave,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => TodoEditSheet(initial: initial, onSave: onSave),
    );
  }

  @override
  State<TodoEditSheet> createState() => _TodoEditSheetState();
}

class _TodoEditSheetState extends State<TodoEditSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late TodoCategory _category;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initial?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.initial?.description ?? '');
    _category = widget.initial?.category ?? TodoCategory.personal;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        _titleController.text,
        _descriptionController.text,
        _category,
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final isEdit = widget.initial != null;

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: 16 + bottomInset,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                isEdit ? 'Edit todo' : 'New todo',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                isEdit ? 'Refine details, then save.' : 'Add a small, doable task.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _titleController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Buy groceries',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return 'Title is required';
                if (value.length > 200) return 'Keep the title under 200 chars';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _descriptionController,
              minLines: 2,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'Add a note, details, or checklist idea…',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<TodoCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_rounded),
              ),
              items: TodoCategory.values
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.label),
                    ),
                  )
                  .toList(growable: false),
              onChanged: _saving ? null : (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _submit,
                icon: Icon(isEdit ? Icons.save : Icons.add),
                label: Text(_saving ? 'Saving...' : (isEdit ? 'Save' : 'Add')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

