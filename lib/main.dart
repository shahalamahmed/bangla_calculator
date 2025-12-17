import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';

void main() {
  runApp(const BanglaCalculatorApp());
}

class BanglaCalculatorApp extends StatelessWidget {
  const BanglaCalculatorApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bangla Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: ThemeMode.system,
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = '';
  String _result = '০';
  bool _isBangla = true;

  final Map<String, String> _banglaDigits = {
    '0': '০',
    '1': '১',
    '2': '২',
    '3': '৩',
    '4': '৪',
    '5': '৫',
    '6': '৬',
    '7': '৭',
    '8': '৮',
    '9': '৯',
  };

  final Map<String, String> _englishDigits = {
    '০': '0',
    '১': '1',
    '২': '2',
    '৩': '3',
    '৪': '4',
    '৫': '5',
    '৬': '6',
    '৭': '7',
    '৮': '8',
    '৯': '9',
  };

  String _convertToBangla(String text) {
    String result = text;
    _banglaDigits.forEach((key, value) {
      result = result.replaceAll(key, value);
    });
    return result;
  }

  String _convertToEnglish(String text) {
    String result = text;
    _englishDigits.forEach((key, value) {
      result = result.replaceAll(key, value);
    });
    return result;
  }

  void _onButtonPressed(String buttonText) {
    setState(() {
      if (buttonText == 'AC') {
        _expression = '';
        _result = _isBangla ? '০' : '0';
      } else if (buttonText == '⌫') {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (buttonText == '=') {
        _calculateResult();
      } else {
        if (['+', '-', '×', '÷', '%'].contains(buttonText)) {
          if (_expression.isNotEmpty &&
              ![
                '+',
                '-',
                '×',
                '÷',
                '%',
              ].contains(_expression[_expression.length - 1])) {
            _expression += buttonText;
          }
        } else {
          _expression += buttonText;
        }
      }
    });
  }

  void _calculateResult() {
    try {
      String englishExpression = _convertToEnglish(_expression);
      englishExpression = englishExpression.replaceAll('×', '*');
      englishExpression = englishExpression.replaceAll('÷', '/');

      GrammarParser p = GrammarParser();
      Expression exp = p.parse(englishExpression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);

      String resultStr = eval.toString();
      if (eval == eval.toInt()) {
        resultStr = eval.toInt().toString();
      }

      _result = _isBangla ? _convertToBangla(resultStr) : resultStr;
    } catch (e) {
      _result = 'Error';
    }
  }

  Color _getButtonColor(String text, bool isDark) {
    if (text == 'AC') return const Color(0xFFFF6B6B);
    if (isDark) {
      if (text == '⌫' || text == '%') return const Color(0xFFA5A5A5);
      if (['+', '-', '×', '÷', '='].contains(text))
        return const Color(0xFFFF9F0A);
      return const Color(0xFF505050);
    } else {
      if (text == '⌫' || text == '%') return const Color(0xFFD4D4D2);
      if (['+', '-', '×', '÷', '='].contains(text))
        return const Color(0xFFFF9F0A);
      return Colors.white;
    }
  }

  Color _getTextColor(String text, bool isDark) {
    if (isDark) {
      return Colors.white;
    } else {
      if (text == 'AC' || text == '⌫' || text == '%') return Colors.black;
      if (['+', '-', '×', '÷', '='].contains(text)) return Colors.white;
      return Colors.black;
    }
  }

  Widget _buildButton(String text, bool isDark, double size) {
    bool isZero = text == (_isBangla ? '০' : '0');

    return Expanded(
      flex: isZero ? 2 : 1,
      child: Container(
        margin: const EdgeInsets.all(2),
        child: ElevatedButton(
          onPressed: () => _onButtonPressed(text),
          style: ElevatedButton.styleFrom(
            backgroundColor: _getButtonColor(text, isDark),
            foregroundColor: _getTextColor(text, isDark),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: EdgeInsets.zero,
            elevation: isDark ? 0 : 4,
          ),
          child: SizedBox(
            height: size,
            child: Center(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: size * 0.35,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenHeight = MediaQuery.of(context).size.height;
    final buttonSize = (screenHeight - 350) / 6;
    final clampedButtonSize = buttonSize.clamp(40.0, 80.0);

    final buttons = [
      ['AC', '⌫', '%', '÷'],
      [
        _isBangla ? '৭' : '7',
        _isBangla ? '৮' : '8',
        _isBangla ? '৯' : '9',
        '×',
      ],
      [
        _isBangla ? '৪' : '4',
        _isBangla ? '৫' : '5',
        _isBangla ? '৬' : '6',
        '-',
      ],
      [
        _isBangla ? '১' : '1',
        _isBangla ? '২' : '2',
        _isBangla ? '৩' : '3',
        '+',
      ],
      [_isBangla ? '০' : '0', '.', '='],
    ];

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF1C1C1E)
          : const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF1C1C1E)
            : const Color(0xFFF5F5F5),
        elevation: 0,
        title: Text(
          'Emrul Calculator',
          style: TextStyle(color: isDark ? Colors.white : Colors.black),
        ),
        actions: [
          IconButton(
            icon: Icon(
              isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            onPressed: () {
              // Theme toggle handled by system
            },
          ),
          IconButton(
            icon: Icon(
              Icons.language,
              color: isDark ? Colors.white70 : Colors.black54,
            ),
            onPressed: () {
              setState(() {
                _isBangla = !_isBangla;
                _result = _isBangla
                    ? _convertToBangla(_result)
                    : _convertToEnglish(_result);
                _expression = _isBangla
                    ? _convertToBangla(_expression)
                    : _convertToEnglish(_expression);
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: Card(
              color: isDark ? const Color(0xFF2C2C2E) : Colors.white,
              elevation: 4,
              margin: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _expression.isEmpty ? '' : _expression,
                        style: TextStyle(
                          fontSize: 24,
                          color: isDark ? Colors.white54 : Colors.black45,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: Text(
                        _result,
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w300,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ...buttons
                      .sublist(0, 4)
                      .map(
                        (row) => Expanded(
                          child: Row(
                            children: row
                                .map(
                                  (btn) => _buildButton(
                                    btn,
                                    isDark,
                                    clampedButtonSize,
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                      ),
                  Expanded(
                    child: Row(
                      children: [
                        _buildButton(
                          _isBangla ? '০' : '0',
                          isDark,
                          clampedButtonSize,
                        ),
                        _buildButton('.', isDark, clampedButtonSize),
                        _buildButton('=', isDark, clampedButtonSize),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
