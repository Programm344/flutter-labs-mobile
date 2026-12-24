import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'rates.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'Конвертер валют',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.blue),
      home: const ConverterPage(),
    ),
  );
}

class ConverterPage extends StatefulWidget {
  final CurrencyRepository repository;

  const ConverterPage({
    super.key,
    this.repository = const CurrencyRepository(),
  });

  @override
  State<ConverterPage> createState() => _ConverterState();
}

class _ConverterState extends State<ConverterPage> {
  String amount = '';
  final history = <String>[];
  final currencies = ['EUR', 'RUB', 'USD', 'CNY', 'GBP', 'KZT'];

  String from = 'EUR';
  String to = 'RUB';
  bool loading = false;
  String? inputError;
  String? error;
  String? result;
  CurrencyRate? rate;

  void clearResult() {
    result = null;
    rate = null;
    error = null;
  }

  void swap() {
    setState(() {
      final oldFrom = from;
      from = to;
      to = oldFrom;
      clearResult();
    });
  }

  String formatAmount(double value, int digits) {
    return value.toStringAsFixed(digits).replaceAll('.', ',');
  }

  String formatRateDate(DateTime value) {
    final day = value.day.toString().padLeft(2, '0');
    final month = value.month.toString().padLeft(2, '0');
    return '$day.$month.${value.year}';
  }

  Future<void> convert() async {
    if (loading) return;

    final text = amount.trim();
    final sum = double.tryParse(text.replaceAll(',', '.'));
    String? message;
    if (text.isEmpty) {
      message = 'Введите сумму';
    } else if (sum == null || !sum.isFinite) {
      message = 'Введите число';
    } else if (sum < 0) {
      message = 'Сумма должна быть неотрицательной';
    }

    setState(() {
      clearResult();
      inputError = message;
      loading = message == null;
    });
    if (message != null || sum == null) return;

    FocusScope.of(context).unfocus();
    CurrencyRate? newRate;
    String? failure;
    try {
      newRate = await widget.repository.getRate(from, to);
    } on TimeoutException {
      failure = 'Сервер долго отвечает. Попробуйте ещё раз.';
    } on http.ClientException {
      failure = 'Не удалось подключиться. Проверьте интернет.';
    } on FormatException {
      failure = 'Сервер прислал неверные данные.';
    } on RateException catch (e) {
      failure = e.message;
    }

    // Пока ждал курс, экран могли закрыть. Вызывать setState тогда уже нельзя.
    if (!mounted) return;
    setState(() {
      loading = false;
      if (newRate == null) {
        error = failure;
        return;
      }
      final total = sum * newRate.value;
      if (!total.isFinite) {
        error = 'Слишком большая сумма.';
        return;
      }
      rate = newRate;
      result = '${formatAmount(total, 2)} $to';
      history.insert(0, '$text $from → $result');
      if (history.length > 10) history.removeLast();
    });
  }

  Widget currencyField(
    String title,
    String value,
    ValueChanged<String> change,
  ) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: title,
        border: const OutlineInputBorder(),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: true,
          items: [
            for (final code in currencies)
              DropdownMenuItem(value: code, child: Text(code)),
          ],
          onChanged: loading
              ? null
              : (code) {
                  if (code != null) change(code);
                },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentRate = rate;
    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер валют')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  enabled: !loading,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  onSubmitted: (_) => convert(),
                  onChanged: (text) => setState(() {
                    amount = text;
                    inputError = null;
                    clearResult();
                  }),
                  decoration: InputDecoration(
                    labelText: 'Сумма',
                    border: const OutlineInputBorder(),
                    errorText: inputError,
                    errorMaxLines: 2,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: currencyField('Из валюты', from, (code) {
                        setState(() {
                          from = code;
                          clearResult();
                        });
                      }),
                    ),
                    IconButton(
                      tooltip: 'Поменять валюты местами',
                      onPressed: loading ? null : swap,
                      icon: const Icon(Icons.swap_horiz),
                    ),
                    Expanded(
                      child: currencyField('В валюту', to, (code) {
                        setState(() {
                          to = code;
                          clearResult();
                        });
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: loading ? null : convert,
                  child: const Text('Конвертировать'),
                ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (result != null && currentRate != null)
                  Card(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Результат'),
                          Text(
                            result!,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '1 $from = ${formatAmount(currentRate.value, 6)} $to',
                          ),
                          Text('Курс на ${formatRateDate(currentRate.date)}'),
                        ],
                      ),
                    ),
                  ),
                ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: const Text('История конвертаций'),
                  children: [
                    if (history.isEmpty)
                      const ListTile(title: Text('Пока пусто')),
                    for (final item in history)
                      ListTile(title: Text(item), dense: true),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
