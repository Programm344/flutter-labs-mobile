const operationSigns = ['+', '−', '×', '÷'];

double calculate(List<String> parts) {
  if (parts.isEmpty || parts.length.isEven) {
    throw const FormatException('Введите число после операции');
  }

  double sum = 0;
  double currentTerm = readNumber(parts.first);

  // В выражении 2 + 3 × 4 число 12 попадёт в сумму целиком.
  for (int index = 1; index < parts.length; index += 2) {
    final sign = parts[index];
    final nextNumber = readNumber(parts[index + 1]);
    if (sign == '×') {
      currentTerm *= nextNumber;
    } else if (sign == '÷') {
      if (nextNumber == 0) {
        throw const FormatException('На ноль делить нельзя');
      }
      currentTerm /= nextNumber;
    } else if (sign == '+') {
      sum += currentTerm;
      currentTerm = nextNumber;
    } else if (sign == '−') {
      sum += currentTerm;
      currentTerm = -nextNumber;
    } else {
      throw const FormatException('Неизвестная операция');
    }
  }

  final result = sum + currentTerm;
  if (!result.isFinite) {
    throw const FormatException('Слишком большое число');
  }
  return result;
}

double readNumber(String text) {
  final number = double.tryParse(text);
  if (number == null || !number.isFinite) {
    throw const FormatException('Некорректное число');
  }
  return number;
}

String formatNumber(double number) {
  if (number == 0) {
    return '0';
  }

  // Показываем 0.3 вместо 0.30000000000000004.
  final roundedNumber = double.parse(number.toStringAsPrecision(12));
  final displayedNumber = roundedNumber.isFinite ? roundedNumber : number;
  final text = displayedNumber.toString();
  if (text.endsWith('.0')) {
    return text.substring(0, text.length - 2);
  }
  return text;
}
