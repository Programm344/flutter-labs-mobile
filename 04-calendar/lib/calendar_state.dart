import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'calendar_event.dart';
import 'event_repository.dart';

class CalendarState extends ChangeNotifier {
  CalendarState(this._repository, DateTime initialDate)
    : _selectedDate = DateUtils.dateOnly(initialDate);

  static final firstDate = DateTime(1900);
  static final lastDate = DateTime(2100, 12, 31);

  final EventRepository _repository;
  DateTime _selectedDate;
  int _nextId = 1;

  DateTime get selectedDate => _selectedDate;
  DateTime get month => DateTime(_selectedDate.year, _selectedDate.month);
  bool get canGoBack => month.isAfter(firstDate);
  bool get canGoForward => !DateUtils.isSameMonth(month, lastDate);
  List<CalendarEvent> get events => _repository.forDay(_selectedDate);
  Map<int, Set<EventCategory>> get monthMarks =>
      _repository.marksForMonth(month);

  int nextEventId() => _nextId++;

  void selectDate(DateTime date) {
    _selectedDate = DateUtils.dateOnly(date);
    notifyListeners();
  }

  void changeMonth(int offset) {
    final nextMonth = DateTime(month.year, month.month + offset);
    if (nextMonth.isBefore(firstDate) || nextMonth.isAfter(lastDate)) return;

    // У февраля может не оказаться дня с тем же номером.
    final lastDay = DateUtils.getDaysInMonth(nextMonth.year, nextMonth.month);
    final day = math.min(_selectedDate.day, lastDay);
    selectDate(DateTime(nextMonth.year, nextMonth.month, day));
  }

  void save(CalendarEvent event) {
    _repository.save(event);
    selectDate(event.date);
  }

  void delete(CalendarEvent event) {
    _repository.delete(event.id);
    notifyListeners();
  }
}
