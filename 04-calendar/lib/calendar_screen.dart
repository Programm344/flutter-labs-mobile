import 'package:flutter/material.dart';

import 'calendar_event.dart';
import 'calendar_state.dart';
import 'event_form.dart';
import 'event_repository.dart';
import 'month_grid.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarState _calendar;

  @override
  void initState() {
    super.initState();
    final today = widget.initialDate ?? DateTime.now();
    _calendar = CalendarState(EventRepository(), today);
  }

  @override
  void dispose() {
    _calendar.dispose();
    super.dispose();
  }

  Future<void> _openForm([CalendarEvent? event]) async {
    final id = event?.id ?? _calendar.nextEventId();
    final saved = await Navigator.of(context).push<CalendarEvent>(
      MaterialPageRoute(
        builder: (context) => EventForm(
          id: id,
          selectedDate: _calendar.selectedDate,
          event: event,
        ),
      ),
    );
    if (mounted && saved != null) _calendar.save(saved);
  }

  Future<void> _confirmDelete(CalendarEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить событие?'),
        content: Text(
          event.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) _calendar.delete(event);
  }

  Widget _monthHeader() {
    final month = MaterialLocalizations.of(context)
        .formatMonthYear(_calendar.month);
    final theme = Theme.of(context);
    return Row(
      children: [
        IconButton(
          tooltip: 'Предыдущий месяц',
          onPressed: _calendar.canGoBack
              ? () => _calendar.changeMonth(-1)
              : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            month,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
        ),
        IconButton(
          tooltip: 'Следующий месяц',
          onPressed: _calendar.canGoForward
              ? () => _calendar.changeMonth(1)
              : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _monthCard() {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
        child: Column(
          children: [
            _monthHeader(),
            MonthGrid(
              month: _calendar.month,
              selectedDate: _calendar.selectedDate,
              marks: _calendar.monthMarks,
              onSelect: _calendar.selectDate,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dates = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь'),
        backgroundColor: theme.scaffoldBackgroundColor,
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 570),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
              child: Align(
                alignment: Alignment.centerRight,
                heightFactor: 1,
                child: FilledButton.icon(
                  onPressed: _openForm,
                  icon: const Icon(Icons.add),
                  label: const Text('Событие'),
                ),
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 570),
            child: ListenableBuilder(
              listenable: _calendar,
              builder: (context, child) {
                final events = _calendar.events;
                return ListView(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
                  children: [
                    _monthCard(),
                    const SizedBox(height: 22),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('События', style: theme.textTheme.titleLarge),
                          Text(
                            dates.formatFullDate(_calendar.selectedDate),
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (events.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(14),
                        child: Text('На этот день событий нет.'),
                      ),
                    for (final event in events)
                      _EventTile(
                        event: event,
                        edit: () => _openForm(event),
                        delete: () => _confirmDelete(event),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.edit,
    required this.delete,
  });

  final CalendarEvent event;
  final VoidCallback edit;
  final VoidCallback delete;

  @override
  Widget build(BuildContext context) {
    final start = event.start.format(context);
    final end = event.end?.format(context);
    final time = end == null ? start : '$start–$end';

    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 6),
      child: ListTile(
        leading: Icon(Icons.circle, size: 12, color: event.category.color),
        title: Text(event.title),
        subtitle: Text('$time · ${event.category.label}'),
        onTap: edit,
        trailing: PopupMenuButton<String>(
          tooltip: 'Действия с событием',
          onSelected: (action) {
            if (action == 'edit') {
              edit();
            } else {
              delete();
            }
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Редактировать')),
            PopupMenuItem(value: 'delete', child: Text('Удалить')),
          ],
        ),
      ),
    );
  }
}
