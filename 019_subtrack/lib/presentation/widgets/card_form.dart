import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';

const _colors = [0xFFDB2777, 0xFF7C3AED, 0xFF0EA5E9, 0xFF0D9488, 0xFFEA8A00];

/// Reads `MM/YY`; null when it is not a valid month.
DateTime? parseExpiry(String text) {
  final match = RegExp(
    r'^(0[1-9]|1[0-2])\s*/\s*(\d{2})$',
  ).firstMatch(text.trim());
  return match == null
      ? null
      : DateTime(2000 + int.parse(match[2]!), int.parse(match[1]!));
}

class CardForm extends StatefulWidget {
  const CardForm({super.key, this.existing});

  final PaymentCard? existing;

  @override
  State<CardForm> createState() => _CardFormState();
}

class _CardFormState extends State<CardForm> {
  final _form = GlobalKey<FormState>();
  late final _label = TextEditingController(text: widget.existing?.label);
  late final _digits = TextEditingController(text: widget.existing?.lastDigits);
  late final _expiry = TextEditingController(
    text: widget.existing == null
        ? null
        : Fmt.pattern('MM/yy', widget.existing!.expires),
  );
  late int _color = widget.existing?.color ?? _colors.first;

  @override
  void dispose() {
    _label.dispose();
    _digits.dispose();
    _expiry.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<PaymentCard>();
    final value = PaymentCard(
      id: widget.existing?.id ?? newId(),
      label: _label.text.trim(),
      lastDigits: _digits.text.trim(),
      expires: parseExpiry(_expiry.text)!,
      color: _color,
    );
    widget.existing == null ? cubit.add(value) : cubit.update(value);
    context.pop();
  }

  String? _validateExpiry(String? value) {
    final month = parseExpiry(value ?? '');
    if (month == null) return 'Write month/year';
    return month.isBefore(monthOf(DateTime.now())) ? 'Already expired' : null;
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.existing == null ? 'Add card' : 'Edit card',
                style: context.text.headlineSmall,
              ),
            ),
            if (widget.existing case final card?)
              IconButton(
                tooltip: 'Remove card',
                onPressed: () => context
                  ..pop<void>()
                  ..removeWithUndo(card, '${card.label} removed'),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
          ],
        ),
        TextFormField(
          key: const ValueKey('card_label'),
          controller: _label,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name of the card'),
          validator: Validators.required,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Expanded(
              child: TextFormField(
                key: const ValueKey('card_digits'),
                controller: _digits,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Last 4 digits'),
                validator: (v) => RegExp(r'^\d{4}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Four digits',
              ),
            ),
            Expanded(
              child: TextFormField(
                key: const ValueKey('card_expiry'),
                controller: _expiry,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(
                  labelText: 'Valid until',
                  hintText: 'MM/YY',
                ),
                validator: _validateExpiry,
              ),
            ),
          ],
        ),
        Row(
          children: [
            for (final (i, c) in _colors.indexed)
              IconButton(
                tooltip: 'Colour ${i + 1}',
                onPressed: () => setState(() => _color = c),
                icon: Icon(
                  c == _color ? Icons.check_circle : Icons.circle,
                  color: Color(c),
                  size: 32,
                ),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save card')),
      ],
    ),
  );
}
