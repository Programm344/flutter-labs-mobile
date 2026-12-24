import 'task.dart';

class TodoRepository {
  final List<Task> _tasks = [];

  List<Task> get tasks => List.unmodifiable(_tasks);

  void add(String title, DateTime? dueDate) {
    _tasks.add(Task(title, dueDate));
  }

  void update(Task task, String title, DateTime? dueDate) {
    task.title = title;
    task.dueDate = dueDate;
  }

  void toggle(Task task) {
    task.isDone = !task.isDone;
  }

  void delete(Task task) {
    _tasks.remove(task);
  }
}
