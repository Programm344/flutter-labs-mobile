import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

const _primary = 'https://open.er-api.com/v6/latest/USD';
const _backup = 'https://latest.currency-api.pages.dev/v1/currencies/usd.json';

Future<Map<String, double>> getRates() async {
  for (final url in [_primary, _backup]) {
    final raw = await _try(url);
    if (raw == null) continue;
    final rates = raw['rates'] ?? raw['usd'];
    if (rates is! Map) continue;

    final result = <String, double>{'USD': 1};
    for (final entry in rates.entries) {
      final value = entry.value;
      if (value is num && value.isFinite && value > 0) {
        result[entry.key.toString().toUpperCase()] = value.toDouble();
      }
    }
    if (result.containsKey('EUR')) return result;
  }
  throw Exception('Курсы недоступны. Проверьте подключение.');
}

Future<Map<String, dynamic>?> _try(String url) async {
  try {
    var res = await http.get(Uri.parse(url)).timeout(Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    return jsonDecode(res.body) as Map<String, dynamic>;
  } catch (e) {
    return null;
  }
}
