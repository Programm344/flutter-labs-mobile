import 'package:flutter/material.dart';

import 'calculation.dart';

void main() {
  runApp(CalcApp());
}

class CalcApp extends StatelessWidget {
  const CalcApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Калькулятор',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blueGrey),
      home: CalcScreen(),
    );
  }
}

class CalcScreen extends StatefulWidget {
  const CalcScreen({super.key});
  @override
  State<CalcScreen> createState() => _CalcScreenState();
}

class _CalcScreenState extends State<CalcScreen> {
  final _tokens = <String>[];
  String _display = '0';
  String? _error;

  // кнопки по рядам
  final _rows = [
    ['C', '⌫', '÷', '×'],
    ['7', '8', '9', '-'],
    ['4', '5', '6', '+'],
    ['1', '2', '3', '='],
    ['0', '.', '', ''],
  ];

  void _press(String ch) {
    if (ch.isEmpty) return;
    setState(() {
      _error = null;
      if (ch == 'C') {
        _tokens.clear();
        _display = '0';
      } else if (ch == '⌫') {
        if (_tokens.isNotEmpty) {
          final last = _tokens.removeLast();
          if (last.length > 1) _tokens.add(last.substring(0, last.length - 1));
        }
        _display = _tokens.isEmpty ? '0' : _tokens.join();
      } else if (ch == '=') {
        try {
          _display = evaluate(_tokens);
          _tokens.clear();
          _tokens.add(_display);
        } on CalcError catch (e) {
          _error = e.message;
        } catch (e) {
          _error = 'Ошибка';
        }
      } else {
        final last = _tokens.isEmpty ? '' : _tokens.last;
        final isNumber = double.tryParse(last) != null;
        if ('+-×÷'.contains(ch)) {
          if (_tokens.isEmpty) _tokens.add('0');
          if (last.isNotEmpty && !isNumber) _tokens.removeLast();
          _tokens.add(ch);
        } else if (isNumber) {
          if (ch == '.' && last.contains('.')) return;
          _tokens.last = last == '0' && ch != '.' ? ch : last + ch;
        } else {
          _tokens.add(ch == '.' ? '0.' : ch);
        }
        _display = _tokens.join();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Калькулятор')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(24),
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_display, style: TextStyle(fontSize: 36)),
                    ),
                    if (_error != null)
                      Text(_error!, style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 4,
                  padding: EdgeInsets.all(8),
                  childAspectRatio: 1.65,
                  children: [
                    for (var row in _rows)
                      for (var b in row)
                        Padding(
                          padding: EdgeInsets.all(4),
                          child: ElevatedButton(
                            onPressed: b.isEmpty ? null : () => _press(b),
                            child: Text(b, style: TextStyle(fontSize: 20)),
                          ),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
