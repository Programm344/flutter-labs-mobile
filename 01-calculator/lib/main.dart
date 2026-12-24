import 'dart:math';

import 'package:flutter/material.dart';

import 'calculation.dart';

void main() {
  runApp(const MaterialApp(title: 'Калькулятор', home: Calculator()));
}

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => CalculatorState();
}

class CalculatorState extends State<Calculator> {
  String currentNumber = '0';
  String savedExpression = '';
  String errorMessage = '';

  // Если набрать «12 +», здесь останется ['12', '+'].
  final expressionParts = <String>[];

  final buttonRows = const [
    ['C', '+/−', '⌫', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['0', '.', '='],
  ];

  List<String> collectExpression() {
    final parts = List<String>.of(expressionParts);
    if (currentNumber.isNotEmpty) {
      parts.add(currentNumber);
    }
    return parts;
  }

  String expressionText() {
    if (savedExpression.isNotEmpty) {
      return savedExpression;
    }
    return collectExpression().join(' ');
  }

  void clear() {
    currentNumber = '0';
    savedExpression = '';
    errorMessage = '';
    expressionParts.clear();
  }

  void pressButton(String label) {
    setState(() {
      if (label == 'C') {
        clear();
      } else if (label == '=') {
        showResult();
      } else if (label == '+/−') {
        changeSign();
      } else if (label == '⌫') {
        deleteLast();
      } else if (operationSigns.contains(label)) {
        addOperation(label);
      } else {
        enterNumber(label);
      }
    });
  }

  void changeSign() {
    if (errorMessage.isNotEmpty) {
      clear();
    }
    savedExpression = '';
    if (currentNumber.isEmpty) {
      currentNumber = '0';
    }
    if (currentNumber.startsWith('-')) {
      currentNumber = currentNumber.substring(1);
    } else {
      currentNumber = '-$currentNumber';
    }
  }

  void addOperation(String sign) {
    if (errorMessage.isNotEmpty) {
      return;
    }
    savedExpression = '';

    // Повторное нажатие операции заменяет предыдущий знак.
    if (currentNumber.isEmpty) {
      expressionParts[expressionParts.length - 1] = sign;
    } else {
      expressionParts.add(currentNumber);
      expressionParts.add(sign);
      currentNumber = '';
    }
  }

  void enterNumber(String symbol) {
    if (savedExpression.isNotEmpty) {
      clear();
    }
    if (currentNumber.isEmpty || currentNumber.contains('e')) {
      currentNumber = '0';
    }

    if (symbol == '.') {
      if (!currentNumber.contains('.')) {
        currentNumber += '.';
      }
    } else if (currentNumber == '0') {
      currentNumber = symbol;
    } else if (currentNumber == '-0') {
      currentNumber = '-$symbol';
    } else if (currentNumber.length < 14) {
      currentNumber += symbol;
    }
  }

  void deleteLast() {
    if (savedExpression.isNotEmpty) {
      clear();
    } else if (currentNumber.isEmpty) {
      expressionParts.removeLast();
      currentNumber = expressionParts.removeLast();
    } else if (currentNumber.length == 1 || currentNumber.contains('e')) {
      currentNumber = '0';
    } else {
      currentNumber = currentNumber.substring(0, currentNumber.length - 1);
      if (currentNumber == '-') {
        currentNumber = '0';
      }
    }
  }

  void showResult() {
    if (savedExpression.isNotEmpty || expressionParts.isEmpty) {
      return;
    }
    // Собираю копию, чтобы после ошибки на дисплее осталось исходное выражение.
    final parts = collectExpression();
    final expression = parts.join(' ');
    try {
      final result = calculate(parts);
      currentNumber = formatNumber(result);
      savedExpression = '$expression =';
      expressionParts.clear();
    } on FormatException catch (problem) {
      errorMessage = problem.message;
      savedExpression = expression;
    }
  }

  Widget buildButton(String label) {
    Color buttonColor = Colors.white;
    Color textColor = const Color(0xff23354c);
    if (operationSigns.contains(label) || label == '=') {
      buttonColor = const Color(0xff365f9f);
      textColor = Colors.white;
    }

    return Expanded(
      flex: label == '0' ? 2 : 1,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton(
          onPressed: () => pressButton(label),
          style: FilledButton.styleFrom(
            backgroundColor: buttonColor,
            foregroundColor: textColor,
            padding: const EdgeInsets.all(6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: const TextStyle(fontSize: 24)),
          ),
        ),
      ),
    );
  }

  Widget buildDisplay(double height) {
    String displayNumber = currentNumber;
    if (errorMessage.isNotEmpty) {
      displayNumber = 'Ошибка';
    } else if (currentNumber.isEmpty) {
      displayNumber = expressionParts[expressionParts.length - 2];
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      padding: const EdgeInsets.all(16),
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xff24354c),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Flexible(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(
                expressionText(),
                maxLines: 1,
                style: const TextStyle(fontSize: 20, color: Color(0xffc7d7ed)),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                displayNumber,
                style: const TextStyle(fontSize: 48, color: Colors.white),
              ),
            ),
          ),
          if (errorMessage.isNotEmpty)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  errorMessage,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Color(0xffffb9ad),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xffe6edf5);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        toolbarHeight: 48,
        title: const Text('Калькулятор'),
        backgroundColor: background,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, availableSpace) {
            final rowCount = buttonRows.length;
            final rowHeight = ((availableSpace.maxHeight - 164) / rowCount)
                .clamp(58.0, 78.0);
            final displayHeight = max(
              136.0,
              availableSpace.maxHeight - rowHeight * rowCount - 32,
            );

            final screenWidgets = <Widget>[buildDisplay(displayHeight)];
            for (final row in buttonRows) {
              final buttons = <Widget>[];
              for (final label in row) {
                buttons.add(buildButton(label));
              }
              screenWidgets.add(
                SizedBox(
                  height: rowHeight,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: buttons,
                  ),
                ),
              );
            }

            return SingleChildScrollView(
              child: Center(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 430),
                  padding: const EdgeInsets.all(12),
                  child: Column(children: screenWidgets),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
