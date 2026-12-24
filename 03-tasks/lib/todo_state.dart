import 'package:flutter/foundation.dart';

import 'task.dart';
import 'todo_repository.dart';

enum TaskFilter { all, active, completed }

class TodoState extends ValueNotifier<List<Task>> {
  TodoState() : super(const []);
  final TodoRepository _repository = TodoRepository();
  TaskFilter _filter = TaskFilter.all;
  String _query = '';

  TaskFilter get filter => _filter;

  void _refresh() {
    // Поиск и фильтр работают вместе, даже если поменять статус задачи.
    value = _repository.tasks.where(_matches).toList();
  }

  bool _matches(Task task) {
    if (_filter == TaskFilter.active && task.isDone) return false;
    if (_filter == TaskFilter.completed && !task.isDone) return false;
    return task.title.toLowerCase().contains(_query);
  }

  void search(String query) {
    _query = query.trim().toLowerCase();
    _refresh();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    _refresh();
  }

  void add(String title, DateTime? dueDate) {
    _repository.add(title, dueDate);
    _refresh();
  }

  void update(Task task, String title, DateTime? dueDate) {
    _repository.update(task, title, dueDate);
    _refresh();
  }

  void toggle(Task task) {
    _repository.toggle(task);
    _refresh();
  }

  void delete(Task task) {
    _repository.delete(task);
    _refresh();
  }
}
