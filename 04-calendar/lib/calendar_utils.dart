// небольшие хелперы для календаря
// сравнение дат делаю вручную чтобы не тащить intl

bool sameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

int daysInMonth(int year, int month) {
  // стандартный трюк: день 0 следующего месяца = последний день этого
  return DateTime(year, month + 1, 0).day;
}

// "12 марта" - для заголовка
String monthRu(int m) {
  const names = [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ];
  return names[m - 1];
}

String monthTitle(int month) {
  const months = [
    'Январь',
    'Февраль',
    'Март',
    'Апрель',
    'Май',
    'Июнь',
    'Июль',
    'Август',
    'Сентябрь',
    'Октябрь',
    'Ноябрь',
    'Декабрь',
  ];
  return months[month - 1];
}
