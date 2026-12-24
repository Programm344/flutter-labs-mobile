import 'package:flutter/material.dart';

import 'calendar_event.dart';

class EventRepository {
  final _events = <int, CalendarEvent>{};

  List<CalendarEvent> forDay(DateTime date) {
    final events = <CalendarEvent>[];
    for (final event in _events.values) {
      if (DateUtils.isSameDay(event.date, date)) {
        events.add(event);
      }
    }

    events.sort((a, b) {
      final byTime = a.start.compareTo(b.start);
      if (byTime != 0) return byTime;
      return a.id.compareTo(b.id);
    });
    return events;
  }

  Map<int, Set<EventCategory>> marksForMonth(DateTime month) {
    final marks = <int, Set<EventCategory>>{};
    for (final event in _events.values) {
      if (!DateUtils.isSameMonth(event.date, month)) continue;
      final day = event.date.day;
      final categories = marks.putIfAbsent(day, () => <EventCategory>{});
      categories.add(event.category);
    }
    return marks;
  }

  void save(CalendarEvent event) {
    _events[event.id] = event;
  }

  void delete(int id) {
    _events.remove(id);
  }
}
