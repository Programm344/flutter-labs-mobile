import 'package:flutter/material.dart';

enum EventCategory {
  study('Учёба', Color(0xff245ca6)),
  personal('Личное', Color(0xff18795d)),
  sport('Спорт', Color(0xff94479e));

  const EventCategory(this.label, this.color);

  final String label;
  final Color color;
}

class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.start,
    required this.category,
    this.end,
  });

  final int id;
  final String title;
  final DateTime date;
  final TimeOfDay start;
  final TimeOfDay? end;
  final EventCategory category;
}
