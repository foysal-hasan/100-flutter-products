import 'package:worldclock/core/core.dart';

/// Single text field that pops with a non-empty name.
class NameSheet extends StatefulWidget {
  const NameSheet({super.key, required this.title, required this.initial});

  final String title;
  final String initial;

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

  void _submit() {
    if (_form.currentState!.validate()) context.pop(_name.text.trim());
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          validator: Validators.required,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    ),
  );
}
