// логика калькулятора
// сделал через два прохода (сначала ×÷, потом +-)

class CalcError implements Exception {
  final String message;
  CalcError(this.message);

  @override
  String toString() => message;
}

String evaluate(List<String> tokens) {
  if (tokens.isEmpty) return '0';

  var nums = <double>[];
  var ops = <String>[];

  for (var t in tokens) {
    var n = double.tryParse(t);
    if (n != null) {
      nums.add(n);
    } else {
      ops.add(t);
    }
  }

  if (nums.length != ops.length + 1)
    throw CalcError('Введите число после знака');
  if (nums.length == 1) return _fmt(nums[0]);

  // сначала умножение и деление
  for (var j = 0; j < ops.length; j++) {
    if (ops[j] == '×') {
      nums[j] = nums[j] * nums[j + 1];
      nums.removeAt(j + 1);
      ops.removeAt(j);
      j--;
    } else if (ops[j] == '÷') {
      if (nums[j + 1] == 0) throw CalcError('На ноль делить нельзя');
      nums[j] = nums[j] / nums[j + 1];
      nums.removeAt(j + 1);
      ops.removeAt(j);
      j--;
    }
  }

  // потом сложение и вычитание
  var result = nums[0];
  for (var j = 0; j < ops.length; j++) {
    if (ops[j] == '+') {
      result += nums[j + 1];
    } else {
      result -= nums[j + 1];
    }
  }

  return _fmt(result);
}

// чтобы не было 5.0 когда 5
String _fmt(double v) {
  if (!v.isFinite) throw CalcError('Слишком большое число');
  if (v == 0) return '0';
  if (v == v.roundToDouble()) return v.round().toString();
  return double.parse(v.toStringAsPrecision(12)).toString();
}
