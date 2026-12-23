import 'package:scanvault/core/core.dart';

/// Single text prompt that pops with the trimmed value.
class NameSheet extends StatefulWidget {
  const NameSheet({
    super.key,
    required this.title,
    this.initial = '',
    this.label = 'Name',
    this.validator,
  });

  final String title;
  final String initial;
  final String label;

  /// Runs after the empty check.
  final String? Function(String value)? validator;

  @override
  State<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<NameSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (_form.currentState!.validate()) context.pop(_name.text.trim());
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
          controller: _name,
          autofocus: true,
          maxLength: 60,
          onFieldSubmitted: (_) => _save(),
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: widget.label, counterText: ''),
          validator: (value) =>
              Validators.required(value) ??
              widget.validator?.call(value!.trim()),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    ),
  );
}
