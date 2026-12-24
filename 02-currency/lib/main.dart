import 'package:flutter/material.dart';
import 'rates.dart';

void main() => runApp(CurrencyApp());

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Валюты',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: CurrencyScreen(),
    );
  }
}

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});
  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  Map<String, double>? _rates;
  String? _err;
  bool _loading = true;
  String _from = 'USD';
  String _to = 'EUR';
  final _amountCtrl = TextEditingController(text: '100');

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      var r = await getRates();
      if (!mounted) return;
      setState(() {
        _rates = r;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = 'Не смог загрузить: $e';
        _loading = false;
      });
    }
  }

  double? get _converted {
    if (_rates == null) return null;
    var amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.'));
    if (amount == null || !amount.isFinite || amount < 0) return null;
    var fromRate = _rates![_from];
    var toRate = _rates![_to];
    if (fromRate == null || toRate == null) return null;
    final total = amount / fromRate * toRate;
    return total.isFinite ? total : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Конвертер')),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : _err != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(_err!),
                  SizedBox(height: 8),
                  ElevatedButton(onPressed: _load, child: Text('Повторить')),
                ],
              ),
            )
          : Padding(
              padding: EdgeInsets.all(16),
              child: ListView(
                children: [
                  TextField(
                    controller: _amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: 'Сумма'),
                    onChanged: (_) => setState(() {}),
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _picker(
                          'Из',
                          _from,
                          (v) => setState(() => _from = v),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _picker(
                          'В',
                          _to,
                          (v) => setState(() => _to = v),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),
                  Text(
                    _converted == null
                        ? '—'
                        : '${_converted!.toStringAsFixed(2)} $_to',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _picker(String label, String value, ValueChanged<String> onCh) {
    var keys = _rates!.keys.toList()..sort();
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [for (var k in keys) DropdownMenuItem(value: k, child: Text(k))],
      onChanged: (v) {
        if (v != null) onCh(v);
      },
    );
  }
}
