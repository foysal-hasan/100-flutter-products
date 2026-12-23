import 'package:packlight/core/core.dart';

/// Asks for one number and pops with it.
class NumberSheet extends StatefulWidget {
  const NumberSheet({
    super.key,
    required this.title,
    required this.suffix,
    required this.initial,
  });

  final String title;
  final String suffix;
  final String initial;

  @override
  State<NumberSheet> createState() => _NumberSheetState();
}

class _NumberSheetState extends State<NumberSheet> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) {
      context.pop(double.parse(_value.text.trim().replaceAll(',', '')));
    }
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        TextFormField(
          controller: _value,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: Validators.number(min: 0, max: 200),
          onFieldSubmitted: (_) => _save(),
          decoration: InputDecoration(suffixText: widget.suffix),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}

/// Asks for one line of text and pops with it.
class TextSheet extends StatefulWidget {
  const TextSheet({super.key, required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<TextSheet> {
  final _form = GlobalKey<FormState>();
  late final _value = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) context.pop(_value.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        TextFormField(
          controller: _value,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          onFieldSubmitted: (_) => _save(),
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
