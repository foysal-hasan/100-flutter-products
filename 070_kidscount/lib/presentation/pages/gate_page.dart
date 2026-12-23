import 'dart:async';
import 'dart:math';

import 'package:kidscount/core/core.dart';

import '../../domain/parent_gate.dart';

/// Multiplication task in front of everything meant for adults.
class GatePage extends StatefulWidget {
  const GatePage({super.key});

  /// True when an adult answered correctly.
  static Future<bool> ask(BuildContext context) async =>
      await context.push<bool>(const GatePage()) ?? false;

  @override
  State<GatePage> createState() => _GatePageState();
}

class _GatePageState extends State<GatePage> {
  final _gate = ParentGate(Random());
  String _typed = '';
  bool _isWrong = false;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _type(int digit) {
    if (_typed.length >= 2 || _gate.secondsLocked > 0) return;
    setState(() {
      _typed += '$digit';
      _isWrong = false;
    });
  }

  void _submit() {
    final answer = int.tryParse(_typed);
    if (answer == null) return;
    if (_gate.open(answer)) {
      context.pop(true);
      return;
    }
    setState(() {
      _typed = '';
      _isWrong = true;
    });
    if (_gate.secondsLocked > 0) {
      _timer?.cancel();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_gate.secondsLocked == 0) timer.cancel();
        setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = _gate.secondsLocked;
    return Scaffold(
      appBar: AppBar(title: const Text('Grown-ups only')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 340),
              child: Column(
                children: [
                  Text(
                    'Solve this to continue',
                    style: context.text.bodyLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${_gate.first} x ${_gate.second}',
                    style: context.text.displayMedium,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: 130,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        width: 2,
                        color: _isWrong
                            ? context.colors.error
                            : context.colors.outlineVariant,
                      ),
                    ),
                    child: Text(_typed, style: context.text.headlineLarge),
                  ),
                  SizedBox(
                    height: 34,
                    child: Center(
                      child: Text(
                        locked > 0
                            ? 'Too many tries. Wait $locked seconds.'
                            : _isWrong
                            ? 'Not right. Here is a new one.'
                            : '',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.error,
                        ),
                      ),
                    ),
                  ),
                  for (final row in const [
                    [1, 2, 3],
                    [4, 5, 6],
                    [7, 8, 9],
                    [-1, 0, -2],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        spacing: 10,
                        children: [
                          for (final key in row)
                            Expanded(
                              child: SizedBox(
                                height: 60,
                                child: switch (key) {
                                  -1 => IconButton(
                                    tooltip: 'Delete',
                                    onPressed: _typed.isEmpty
                                        ? null
                                        : () => setState(() => _typed = ''),
                                    icon: const Icon(Icons.backspace_outlined),
                                  ),
                                  -2 => FilledButton(
                                    onPressed: _typed.isEmpty || locked > 0
                                        ? null
                                        : _submit,
                                    child: const Text('OK'),
                                  ),
                                  _ => OutlinedButton(
                                    onPressed: () => _type(key),
                                    child: Text(
                                      '$key',
                                      style: context.text.headlineSmall,
                                    ),
                                  ),
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
