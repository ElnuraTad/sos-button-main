import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../home/home_screen.dart';
import '../sos_trigger.dart';

/// Stealth disguise. Looks like a working calculator. The user enters their
/// secret unlock code on the keypad and presses "=" to reveal the real SOS app.
/// Optionally a panic code triggers SOS silently without leaving the calc UI.
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  String _input = '';
  String _result = '';
  bool _justEvaluated = false;

  @override
  Widget build(BuildContext context) {
    // Preview mode — pushed on top of the app from settings, so we can pop.
    // In real stealth mode the calculator is the navigator root and has nothing
    // to pop back to; in that case we hide the exit button to preserve the
    // disguise (the user must use a secret code).
    final isPreview = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            if (isPreview)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back,
                        color: Colors.white70, size: 18),
                    label: const Text(
                      'Exit preview',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (_input.isNotEmpty)
                      Text(
                        _input,
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 28,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    const SizedBox(height: 8),
                    FittedBox(
                      child: Text(
                        _result.isEmpty ? '0' : _result,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 86,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: Column(
                children: [
                  _row(['AC', '+/-', '%', '÷']),
                  _row(['7', '8', '9', '×']),
                  _row(['4', '5', '6', '−']),
                  _row(['1', '2', '3', '+']),
                  _rowZero(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<String> labels) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: labels.map((l) => _btn(l)).toList(),
      ),
    );
  }

  Widget _rowZero() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(flex: 2, child: _btn('0', flex: 2)),
          Expanded(child: _btn('.')),
          Expanded(child: _btn('=')),
        ],
      ),
    );
  }

  Widget _btn(String label, {int flex = 1}) {
    final isOp = ['÷', '×', '−', '+', '='].contains(label);
    final isFn = ['AC', '+/-', '%'].contains(label);
    final color = isOp
        ? const Color(0xFFFF9500)
        : (isFn ? const Color(0xFFA5A5A5) : const Color(0xFF333333));
    final fg = isFn ? Colors.black : Colors.white;
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: AspectRatio(
          aspectRatio: flex == 2 ? 2.1 : 1,
          child: Material(
            color: color,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => _onPressed(label),
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontSize: 32,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _onPressed(String label) async {
    HapticFeedback.lightImpact();
    final settings = ref.read(settingsProvider);

    if (label == 'AC') {
      setState(() {
        _input = '';
        _result = '';
        _justEvaluated = false;
      });
      return;
    }
    if (label == '=') {
      // Check secret codes BEFORE evaluating.
      final code = _input.replaceAll(RegExp(r'[^0-9]'), '');
      // Universal "disable stealth" escape hatch — typing 0000 + "=" turns
      // stealth off and opens the real app. Lets the user recover if they
      // forget their custom unlock code.
      if (code == '0000') {
        await ref.read(settingsProvider.notifier).setStealthMode(false);
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        return;
      }
      if (code.isNotEmpty && code == settings.stealthUnlockCode) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
        return;
      }
      if (code.isNotEmpty && code == settings.stealthPanicCode) {
        // Silently fire SOS, keep calculator UI.
        setState(() {
          _input = '';
          _result = '0';
        });
        if (!mounted) return;
        // Show countdown so accidental panic-codes can be cancelled.
        await triggerSos(context, ref);
        return;
      }
      _evaluate();
      return;
    }
    if (label == '+/-') {
      setState(() {
        if (_result.startsWith('-')) {
          _result = _result.substring(1);
        } else if (_result.isNotEmpty && _result != '0') {
          _result = '-$_result';
        }
      });
      return;
    }
    if (label == '%') {
      setState(() {
        final v = double.tryParse(_result);
        if (v != null) _result = (v / 100).toString();
      });
      return;
    }

    setState(() {
      if (_justEvaluated && !['÷', '×', '−', '+'].contains(label)) {
        _input = '';
        _result = '';
      }
      _justEvaluated = false;
      _input += label;
      _result = _input;
    });
  }

  void _evaluate() {
    try {
      // Lightweight evaluator: replace symbols, then split on operators.
      final expr = _input
          .replaceAll('×', '*')
          .replaceAll('÷', '/')
          .replaceAll('−', '-');
      final result = _eval(expr);
      setState(() {
        _result = _format(result);
        _justEvaluated = true;
      });
    } catch (_) {
      setState(() => _result = 'Error');
    }
  }

  // Tiny shunting-yard style evaluator. Supports + - * / and parens-free numbers.
  double _eval(String expr) {
    final tokens = <Object>[];
    final buf = StringBuffer();
    for (var i = 0; i < expr.length; i++) {
      final ch = expr[i];
      if ('+-*/'.contains(ch) && buf.isNotEmpty) {
        tokens.add(double.parse(buf.toString()));
        tokens.add(ch);
        buf.clear();
      } else {
        buf.write(ch);
      }
    }
    if (buf.isNotEmpty) tokens.add(double.parse(buf.toString()));

    // Apply * and / first.
    final mid = <Object>[];
    var i = 0;
    while (i < tokens.length) {
      final t = tokens[i];
      if (t == '*' || t == '/') {
        final a = mid.removeLast() as double;
        final b = tokens[i + 1] as double;
        mid.add(t == '*' ? a * b : a / b);
        i += 2;
      } else {
        mid.add(t);
        i++;
      }
    }
    // Then + and -.
    var acc = mid.first as double;
    for (var j = 1; j < mid.length; j += 2) {
      final op = mid[j];
      final v = mid[j + 1] as double;
      acc = op == '+' ? acc + v : acc - v;
    }
    return acc;
  }

  String _format(double v) {
    if (v == v.truncate()) return v.toInt().toString();
    return v.toString();
  }
}
