import 'package:flutter/material.dart';
import 'todo_repository.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});
  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final repo = TodoRepository();
  final ctrl = TextEditingController();

  @override
  void dispose() {
    ctrl.dispose();
    repo.dispose();
    super.dispose();
  }

  void _add() {
    repo.add(ctrl.text);
    ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Задачи'),
        actions: [
          // счётчик невыполненных
          ListenableBuilder(
            listenable: repo,
            builder: (_, __) => Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16),
                child: Text('${repo.pendingCount} активных'),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: ctrl,
                    decoration: InputDecoration(hintText: 'Что сделать?'),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                IconButton(icon: Icon(Icons.add), onPressed: _add),
              ],
            ),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: repo,
              builder: (_, __) {
                final tasks = repo.all;
                if (tasks.isEmpty) {
                  return Center(child: Text('Список пуст'));
                }
                return ListView.builder(
                  itemCount: tasks.length,
                  itemBuilder: (_, i) {
                    var t = tasks[i];
                    return Dismissible(
                      key: ValueKey(t.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: EdgeInsets.only(right: 20),
                        child: Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => repo.remove(t.id),
                      child: CheckboxListTile(
                        value: t.done,
                        title: Text(
                          t.title,
                          style: t.done
                              ? TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        onChanged: (_) => repo.toggle(t.id),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
