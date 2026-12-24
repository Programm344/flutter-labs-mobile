import 'package:flutter/material.dart';

import 'calendar_event.dart';

class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.marks,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selectedDate;
  final Map<int, Set<EventCategory>> marks;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    const weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    final colors = Theme.of(context).colorScheme;
    final firstColumn = month.weekday - DateTime.monday;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    // Если месяц начался в среду, перед первым числом две пустые клетки.
    final weekCount = ((firstColumn + days) / 7).ceil();
    final today = DateTime.now();

    return Table(
      children: [
        TableRow(
          children: [
            for (final weekday in weekdays)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  weekday,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
          ],
        ),
        for (var week = 0; week < weekCount; week++)
          TableRow(
            children: [
              for (var column = 0; column < 7; column++)
                _cell(week * 7 + column - firstColumn + 1, days, today),
            ],
          ),
      ],
    );
  }

  Widget _cell(int day, int days, DateTime today) {
    if (day < 1 || day > days) return const SizedBox(height: 50);

    final date = DateTime(month.year, month.month, day);
    return _DayCell(
      date: date,
      today: DateUtils.isSameDay(today, date),
      selected: DateUtils.isSameDay(selectedDate, date),
      categories: marks[day] ?? const {},
      onTap: () => onSelect(date),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.today,
    required this.selected,
    required this.categories,
    required this.onTap,
  });

  final DateTime date;
  final bool today;
  final bool selected;
  final Set<EventCategory> categories;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final label = MaterialLocalizations.of(context).formatFullDate(date);

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? colors.primary : null,
                  border: today && !selected
                      ? Border.all(color: colors.primary)
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${date.day}',
                    style: TextStyle(
                      color: selected ? colors.onPrimary : colors.onSurface,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final category in categories)
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        width: 5,
                        decoration: BoxDecoration(
                          color: category.color,
                          shape: BoxShape.circle,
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
