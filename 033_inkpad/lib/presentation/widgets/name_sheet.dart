import 'package:inkpad/core/core.dart';

/// Single-field sheet that pops with the entered text.
class NameSheet extends StatefulWidget {
  const NameSheet({
    super.key,
    required this.title,
    this.initial = '',
    this.helper,
  });

  final String title;
  final String initial;
  final String? helper;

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
      children: [
        Text(widget.title, style: context.text.titleLarge),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 24,
          validator: Validators.required,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'Name',
            helperText: widget.helper,
          ),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _submit, child: const Text('Save')),
      ],
    ),
  );
}
