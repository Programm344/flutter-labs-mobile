import 'package:flutter/material.dart';

import 'calendar_utils.dart';

void main() => runApp(CalendarApp());

class CalendarApp extends StatelessWidget {
  const CalendarApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Календарь',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: CalendarScreen(),
    );
  }
}

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _month = DateTime.now();
  DateTime _selected = DateTime.now();
  // события по дате в формате yyyy-mm-dd
  final _events = <String, List<String>>{};

  String _key(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _changeMonth(int offset) {
    setState(() {
      _month = DateTime(_month.year, _month.month + offset);
      _selected = _month;
    });
  }

  Future<void> _addEvent() async {
    var title = '';
    var ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Событие на ${_selected.day} ${monthRu(_selected.month)}'),
        content: TextField(
          autofocus: true,
          onChanged: (text) => title = text.trim(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('ОК'),
          ),
        ],
      ),
    );
    if (mounted && ok == true && title.isNotEmpty) {
      setState(() {
        _events.putIfAbsent(_key(_selected), () => []).add(title);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var first = DateTime(_month.year, _month.month, 1);
    var total = daysInMonth(_month.year, _month.month);
    // сколько пустых клеток в начале (пн=0)
    var shift = first.weekday - 1;

    return Scaffold(
      appBar: AppBar(title: Text('Календарь')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(Icons.chevron_left),
                    onPressed: () => _changeMonth(-1),
                  ),
                  Text(
                    '${monthTitle(_month.month)} ${_month.year}',
                    style: TextStyle(fontSize: 18),
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right),
                    onPressed: () => _changeMonth(1),
                  ),
                ],
              ),
              Row(
                children: [
                  for (var d in ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'])
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            d,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 7,
                children: [
                  for (var i = 0; i < shift; i++) SizedBox(),
                  for (var i = 1; i <= total; i++)
                    Builder(
                      builder: (_) {
                        var day = DateTime(_month.year, _month.month, i);
                        var isSel = sameDay(day, _selected);
                        var isToday = sameDay(day, DateTime.now());
                        var hasEv = _events.containsKey(_key(day));
                        return InkWell(
                          onTap: () => setState(() => _selected = day),
                          child: Container(
                            margin: EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: isSel ? Colors.indigo : null,
                              border: isToday
                                  ? Border.all(color: Colors.indigo)
                                  : null,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Text(
                                    '$i',
                                    style: TextStyle(
                                      color: isSel ? Colors.white : null,
                                    ),
                                  ),
                                ),
                                if (hasEv)
                                  Positioned(
                                    bottom: 4,
                                    right: 4,
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: isSel
                                            ? Colors.white
                                            : Colors.indigo,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
              // панель выбранного дня
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_selected.day} ${monthRu(_selected.month)}',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          icon: Icon(Icons.add, size: 18),
                          label: Text('Событие'),
                          onPressed: _addEvent,
                        ),
                      ],
                    ),
                    if (_events[_key(_selected)]?.isEmpty ?? true)
                      Text('Событий нет', style: TextStyle(color: Colors.grey))
                    else
                      for (var e in _events[_key(_selected)]!)
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 2),
                          child: Text('• $e'),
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
