import 'package:flutter/material.dart';
import 'todo_screen.dart';

void main() => runApp(TodoApp());

class TodoApp extends StatelessWidget {
  const TodoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Задачи',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Color(0xFF176B58)),
      home: TodoScreen(),
    );
  }
}
