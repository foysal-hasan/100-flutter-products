import 'package:calcify/core/core.dart';
import 'package:flutter/services.dart';

import '../../domain/maths_tools.dart';
import '../widgets/shared.dart';

/// Converts between hex, decimal, octal and binary, with bitwise operations.
class BasePage extends StatefulWidget {
  const BasePage({super.key});

  @override
  State<BasePage> createState() => _BasePageState();
}

class _BasePageState extends State<BasePage> {
  final _a = TextEditingController(text: '202');
  final _b = TextEditingController(text: '15');
  NumberBase _base = NumberBase.dec;
  BitOperation? _operation;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  BigInt? _parse(TextEditingController field) {
    final text = field.text.trim();
    return _base.accepts(text) ? BigInt.parse(text, radix: _base.radix) : null;
  }

  /// Keeps the entered values when the base changes.
  void _setBase(NumberBase base) {
    for (final field in [_a, _b]) {
      final value = _parse(field);
      if (value != null) {
        field.text = value.toRadixString(base.radix).toUpperCase();
      }
    }
    setState(() => _base = base);
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) context.toast('Copied $text');
  }

  Widget _field(TextEditingController controller, String label) => TextField(
    controller: controller,
    autocorrect: false,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      labelText: label,
      errorText: controller.text.isEmpty || _parse(controller) != null
          ? null
          : 'Not a ${_base.label} number',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final a = _parse(_a);
    final b = _parse(_b);
    final operation = _operation;
    final value = operation == null
        ? a
        : a == null || b == null
        ? null
        : operation.apply(a, b);
    return ToolScaffold(
      title: 'Number bases',
      children: [
        SegmentedButton<NumberBase>(
          showSelectedIcon: false,
          segments: [
            for (final base in NumberBase.values)
              ButtonSegment(value: base, label: Text(base.label)),
          ],
          selected: {_base},
          onSelectionChanged: (v) => _setBase(v.first),
        ),
        const SizedBox(height: 16),
        _field(_a, operation == null ? 'Value' : 'A'),
        const SizedBox(height: 12),
        ChoiceChips<BitOperation?>(
          values: const [null, ...BitOperation.values],
          selected: operation,
          labelOf: (o) => o?.label ?? 'Convert',
          onSelected: (o) => setState(() => _operation = o),
        ),
        if (operation != null) ...[const SizedBox(height: 12), _field(_b, 'B')],
        const SizedBox(height: 20),
        if (value == null)
          const InputHint('Enter a whole number in the chosen base.')
        else ...[
          for (final base in NumberBase.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AppCard(
                onTap: () =>
                    _copy(value.toRadixString(base.radix).toUpperCase()),
                child: Row(
                  children: [
                    SizedBox(
                      width: 52,
                      child: Text(
                        base.label,
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        base.format(value),
                        textAlign: TextAlign.end,
                        style: context.text.titleLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.copy_rounded, size: 18),
                  ],
                ),
              ),
            ),
          Text(
            '${value.bitLength} bits',
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
