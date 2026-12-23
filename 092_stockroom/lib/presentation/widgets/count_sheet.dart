import 'package:stockroom/core/core.dart';

import '../../domain/stock_count.dart';
import 'form_fields.dart';

/// Enters the counted units of one shelf.
class CountSheet extends StatefulWidget {
  const CountSheet(
    this.line, {
    super.key,
    required this.hideExpected,
    required this.onSave,
  });

  final CountLine line;
  final bool hideExpected;
  final ValueChanged<int> onSave;

  @override
  State<CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends State<CountSheet> {
  final _form = GlobalKey<FormState>();
  late final _units = TextEditingController(
    text: widget.line.counted?.toString(),
  );

  @override
  void dispose() {
    _units.dispose();
    super.dispose();
  }

  void _save(int units) {
    widget.onSave(units);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          '${widget.line.bin} · ${widget.line.name}',
          style: context.text.titleLarge,
        ),
        CountField(controller: _units, label: 'Units on the shelf'),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              _save(int.parse(_units.text.trim()));
            }
          },
          child: const Text('Save count'),
        ),
        if (!widget.hideExpected)
          OutlinedButton(
            onPressed: () => _save(widget.line.expected),
            child: Text('Matches the books (${widget.line.expected})'),
          ),
      ],
    ),
  );
}
