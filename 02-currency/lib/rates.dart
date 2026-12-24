import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class CurrencyRate {
  final double value;
  final DateTime date;

  const CurrencyRate(this.value, this.date);
}

class ApiClient {
  final http.Client? client;

  const ApiClient([this.client]);

  Future<String> getRates(String from) async {
    final path = '/v1/currencies/$from.json';
    final primary = Uri.https(
      'cdn.jsdelivr.net',
      '/npm/@fawazahmed0/currency-api@latest$path',
    );
    final first = await tryPrimary(primary);
    if (first != null && first.statusCode == 200) return first.body;

    final response = await get(
      Uri.https('latest.currency-api.pages.dev', path),
    );
    if (response.statusCode != 200) {
      throw RateException('Сервер вернул ошибку HTTP ${response.statusCode}.');
    }
    return response.body;
  }

  Future<http.Response?> tryPrimary(Uri uri) async {
    try {
      return await get(uri);
    } on http.ClientException {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<http.Response> get(Uri uri) {
    return (client?.get(uri) ?? http.get(uri)).timeout(
      const Duration(seconds: 5),
    );
  }
}

class CurrencyRepository {
  final ApiClient api;

  const CurrencyRepository([this.api = const ApiClient()]);

  Future<CurrencyRate> getRate(String from, String to) async {
    final base = from.toLowerCase();
    final data = jsonDecode(await api.getRates(base));
    if (data is! Map<String, dynamic>) {
      throw const FormatException();
    }

    final rates = data[base];
    final dateText = data['date'];
    final date = dateText is String ? DateTime.tryParse(dateText) : null;
    final value = rates is Map<String, dynamic>
        ? rates[to.toLowerCase()]
        : null;

    if (date == null || value is! num || !value.isFinite || value <= 0) {
      throw const FormatException();
    }
    return CurrencyRate(value.toDouble(), date);
  }
}

class RateException implements Exception {
  final String message;

  const RateException(this.message);
}
