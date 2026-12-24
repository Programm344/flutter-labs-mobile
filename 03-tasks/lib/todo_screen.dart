import 'package:flutter/material.dart';

import 'task.dart';
import 'task_form.dart';
import 'todo_state.dart';

enum TaskAction { edit, delete }

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final _state = TodoState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _openForm([Task? task]) async {
    final input = await Navigator.push<TaskInput>(
      context,
      MaterialPageRoute(builder: (context) => TaskForm(task: task)),
    );
    if (!mounted || input == null) {
      return;
    }
    if (task == null) {
      _state.add(input.title, input.dueDate);
    } else {
      _state.update(task, input.title, input.dueDate);
    }
  }

  Future<void> _delete(Task task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить задачу?'),
          content: Text(
            task.title,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить'),
            ),
          ],
        );
      },
    );
    if (mounted && confirmed == true) {
      _state.delete(task);
    }
  }

  Widget _filterChip(String label, TaskFilter filter) {
    return ChoiceChip(
      label: Text(label),
      showCheckmark: false,
      selected: _state.filter == filter,
      onSelected: (_) => _state.setFilter(filter),
    );
  }

  Widget _taskTile(Task task) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final format = MaterialLocalizations.of(context).formatCompactDate;
    final dueDate = task.dueDate;
    final dateText = dueDate == null
        ? 'Создана ${format(task.createdAt)}'
        : 'До ${format(dueDate)}';

    return Card(
      key: ObjectKey(task),
      elevation: 0,
      color: task.isDone ? colors.surfaceContainerLow : colors.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(14),
      ),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 4, right: 4),
        leading: Checkbox(
          value: task.isDone,
          semanticLabel: task.title,
          onChanged: (_) => _state.toggle(task),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: task.isDone ? colors.onSurfaceVariant : colors.onSurface,
            decoration: task.isDone ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(dateText),
        trailing: PopupMenuButton<TaskAction>(
          tooltip: 'Действия с задачей',
          onSelected: (action) {
            if (action == TaskAction.edit) {
              _openForm(task);
            } else {
              _delete(task);
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: TaskAction.edit, child: Text('Изменить')),
            PopupMenuItem(value: TaskAction.delete, child: Text('Удалить')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 20,
        title: Text(
          'Мои задачи',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<Task>>(
          valueListenable: _state,
          builder: (context, tasks, child) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                TextField(
                  onChanged: _state.search,
                  decoration: InputDecoration(
                    labelText: 'Поиск по названию',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: colors.surfaceContainerLowest,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _filterChip('Все', TaskFilter.all),
                    _filterChip('Активные', TaskFilter.active),
                    _filterChip('Выполненные', TaskFilter.completed),
                  ],
                ),
                const SizedBox(height: 12),
                if (tasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Text(
                      'В списке нет задач',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                for (final task in tasks) _taskTile(task),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Добавить'),
      ),
    );
  }
}
