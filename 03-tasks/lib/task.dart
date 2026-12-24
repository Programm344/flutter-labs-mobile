class Task {
  Task(this.title, this.dueDate) : createdAt = DateTime.now();

  String title;
  final DateTime createdAt;
  DateTime? dueDate;
  bool isDone = false;
}
