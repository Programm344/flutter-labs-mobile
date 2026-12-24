import 'package:flutter/foundation.dart';

// задачи просто в памяти, чтоб без бд
class Todo {
  final String id;
  String title;
  bool done;
  DateTime created;

  Todo(this.title)
    : id = DateTime.now().microsecondsSinceEpoch.toString(),
      done = false,
      created = DateTime.now();
}

class TodoRepository extends ChangeNotifier {
  final _items = <Todo>[];

  List<Todo> get all => List.unmodifiable(_items);

  void add(String title) {
    if (title.trim().isEmpty) return;
    _items.insert(0, Todo(title.trim()));
    notifyListeners();
  }

  void toggle(String id) {
    var t = _items.firstWhere((e) => e.id == id);
    t.done = !t.done;
    notifyListeners();
  }

  void remove(String id) {
    _items.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  int get pendingCount => _items.where((e) => !e.done).length;
}
