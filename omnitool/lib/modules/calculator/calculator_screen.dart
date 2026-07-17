import 'package:flutter/material.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _display = '0';
  String _expression = '';
  double? _accumulator;
  String? _pendingOp;
  bool _startNewNumber = true;
  bool _hasError = false;

  void _reset() {
    setState(() {
      _display = '0';
      _expression = '';
      _accumulator = null;
      _pendingOp = null;
      _startNewNumber = true;
      _hasError = false;
    });
  }

  void _onDigit(String digit) {
    if (_hasError) _reset();
    setState(() {
      if (_startNewNumber) {
        _display = digit;
        _startNewNumber = false;
      } else {
        _display = _display == '0' ? digit : _display + digit;
      }
    });
  }

  void _onDecimal() {
    if (_hasError) _reset();
    setState(() {
      if (_startNewNumber) {
        _display = '0.';
        _startNewNumber = false;
      } else if (!_display.contains('.')) {
        _display = '$_display.';
      }
    });
  }

  void _onBackspace() {
    if (_hasError) {
      _reset();
      return;
    }
    setState(() {
      if (_startNewNumber) return;
      if (_display.length <= 1) {
        _display = '0';
        _startNewNumber = true;
      } else {
        _display = _display.substring(0, _display.length - 1);
      }
    });
  }

  double? _compute(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
    }
    return null;
  }

  String _formatNumber(double n) {
    if (n.isNaN || n.isInfinite) return 'Error';
    if (n == n.roundToDouble() && n.abs() < 1e15) {
      return n.toInt().toString();
    }
    var s = n.toStringAsFixed(8);
    s = s.replaceFirst(RegExp(r'0+$'), '');
    s = s.replaceFirst(RegExp(r'\.$'), '');
    return s;
  }

  void _onOperator(String op) {
    if (_hasError) return;
    final current = double.tryParse(_display) ?? 0;
    setState(() {
      if (_pendingOp != null && !_startNewNumber) {
        final result = _compute(_accumulator!, current, _pendingOp!);
        if (result == null) {
          _display = 'Error';
          _expression = '';
          _hasError = true;
          return;
        }
        _accumulator = result;
        _display = _formatNumber(result);
      } else {
        _accumulator = current;
      }
      _pendingOp = op;
      _expression = '${_formatNumber(_accumulator!)} $op';
      _startNewNumber = true;
    });
  }

  void _onPercent() {
    if (_hasError) return;
    final current = double.tryParse(_display) ?? 0;
    final result = (_pendingOp != null && _accumulator != null)
        ? _accumulator! * (current / 100)
        : current / 100;
    setState(() {
      _display = _formatNumber(result);
      _startNewNumber = true;
    });
  }

  void _onEquals() {
    if (_hasError || _pendingOp == null || _accumulator == null) return;
    final current = double.tryParse(_display) ?? 0;
    setState(() {
      final result = _compute(_accumulator!, current, _pendingOp!);
      if (result == null) {
        _display = 'Error';
        _hasError = true;
      } else {
        _expression = '${_formatNumber(_accumulator!)} $_pendingOp ${_formatNumber(current)} =';
        _display = _formatNumber(result);
      }
      _accumulator = null;
      _pendingOp = null;
      _startNewNumber = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculator')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _expression,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _display,
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  Row(children: [
                    _CalcButton(label: 'C', onTap: _reset, variant: _ButtonVariant.function),
                    _CalcButton(label: '⌫', onTap: _onBackspace, variant: _ButtonVariant.function),
                    _CalcButton(label: '%', onTap: _onPercent, variant: _ButtonVariant.function),
                    _CalcButton(label: '÷', onTap: () => _onOperator('÷'), variant: _ButtonVariant.operatorBtn),
                  ]),
                  Row(children: [
                    _CalcButton(label: '7', onTap: () => _onDigit('7')),
                    _CalcButton(label: '8', onTap: () => _onDigit('8')),
                    _CalcButton(label: '9', onTap: () => _onDigit('9')),
                    _CalcButton(label: '×', onTap: () => _onOperator('×'), variant: _ButtonVariant.operatorBtn),
                  ]),
                  Row(children: [
                    _CalcButton(label: '4', onTap: () => _onDigit('4')),
                    _CalcButton(label: '5', onTap: () => _onDigit('5')),
                    _CalcButton(label: '6', onTap: () => _onDigit('6')),
                    _CalcButton(label: '−', onTap: () => _onOperator('−'), variant: _ButtonVariant.operatorBtn),
                  ]),
                  Row(children: [
                    _CalcButton(label: '1', onTap: () => _onDigit('1')),
                    _CalcButton(label: '2', onTap: () => _onDigit('2')),
                    _CalcButton(label: '3', onTap: () => _onDigit('3')),
                    _CalcButton(label: '+', onTap: () => _onOperator('+'), variant: _ButtonVariant.operatorBtn),
                  ]),
                  Row(children: [
                    _CalcButton(label: '0', flex: 2, onTap: () => _onDigit('0')),
                    _CalcButton(label: '.', onTap: _onDecimal),
                    _CalcButton(label: '=', onTap: _onEquals, variant: _ButtonVariant.equals),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ButtonVariant { digit, operatorBtn, function, equals }

class _CalcButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final _ButtonVariant variant;
  final int flex;

  const _CalcButton({
    required this.label,
    required this.onTap,
    this.variant = _ButtonVariant.digit,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color background;
    final Color foreground;
    switch (variant) {
      case _ButtonVariant.operatorBtn:
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
        break;
      case _ButtonVariant.function:
        background = scheme.secondaryContainer;
        foreground = scheme.onSecondaryContainer;
        break;
      case _ButtonVariant.equals:
        background = scheme.primary;
        foreground = scheme.onPrimary;
        break;
      case _ButtonVariant.digit:
        background = scheme.surfaceContainerHighest;
        foreground = scheme.onSurface;
        break;
    }
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AspectRatio(
          aspectRatio: flex == 2 ? 2.3 : 1,
          child: Material(
            color: background,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(fontSize: 24, color: foreground),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
