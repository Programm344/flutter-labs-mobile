import 'package:flutter/material.dart';

import 'calendar_event.dart';
import 'calendar_state.dart';

class EventForm extends StatefulWidget {
  const EventForm({
    super.key,
    required this.id,
    required this.selectedDate,
    this.event,
  });

  final int id;
  final DateTime selectedDate;
  final CalendarEvent? event;

  @override
  State<EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<EventForm> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.event?.title);
  late DateTime _date = widget.event?.date ?? widget.selectedDate;
  late TimeOfDay _start =
      widget.event?.start ?? const TimeOfDay(hour: 9, minute: 0);
  late TimeOfDay? _end = widget.event?.end;
  late EventCategory _category = widget.event?.category ?? EventCategory.study;
  String? _timeError;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: CalendarState.firstDate,
      lastDate: CalendarState.lastDate,
    );
    if (mounted && date != null) setState(() => _date = date);
  }

  Future<void> _pickTime({required bool ending}) async {
    final time = await showTimePicker(
      context: context,
      initialTime: ending ? _end ?? _start : _start,
    );
    if (!mounted || time == null) return;
    setState(() {
      if (ending) {
        _end = time;
      } else {
        _start = time;
      }
      _timeError = null;
    });
  }

  void _save() {
    final titleIsValid = _form.currentState!.validate();
    final end = _end;
    final wrongTime = end != null && end.compareTo(_start) <= 0;
    setState(() {
      _timeError = wrongTime ? 'Окончание должно быть позже начала.' : null;
    });
    if (!titleIsValid || wrongTime) return;

    Navigator.pop(
      context,
      CalendarEvent(
        id: widget.id,
        title: _title.text.trim(),
        date: _date,
        start: _start,
        end: end,
        category: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.event == null ? 'Новое событие' : 'Редактировать событие',
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _title,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Название',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Введите название'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.calendar_today_outlined),
                    title: const Text('Дата'),
                    subtitle: Text(dates.formatFullDate(_date)),
                    onTap: _pickDate,
                  ),
                  ListTile(
                    leading: const Icon(Icons.schedule),
                    title: const Text('Начало'),
                    subtitle: Text(_start.format(context)),
                    onTap: () => _pickTime(ending: false),
                  ),
                  ListTile(
                    leading: const Icon(Icons.event_available_outlined),
                    title: const Text('Окончание'),
                    subtitle: Text(_end?.format(context) ?? 'Не указано'),
                    onTap: () => _pickTime(ending: true),
                    trailing: _end == null
                        ? null
                        : IconButton(
                            tooltip: 'Убрать время окончания',
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(() {
                              _end = null;
                              _timeError = null;
                            }),
                          ),
                  ),
                  if (_timeError case final error?)
                    Padding(
                      padding: const EdgeInsets.only(left: 16, bottom: 8),
                      child: Text(
                        error,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<EventCategory>(
                    initialValue: _category,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Категория',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      for (final category in EventCategory.values)
                        DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 12,
                                color: category.color,
                              ),
                              const SizedBox(width: 8),
                              Flexible(child: Text(category.label)),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _category = value);
                    },
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _save,
                    child: const Text('Сохранить'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
