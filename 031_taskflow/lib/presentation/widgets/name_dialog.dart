import 'package:taskflow/core/core.dart';

/// Asks for a single short text. Returns null when cancelled.
Future<String?> askName(
  BuildContext context, {
  required String title,
  required String label,
  String? initial,
}) => showDialog<String>(
  context: context,
  builder: (_) => _NameDialog(title: title, label: label, initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.label, this.initial});

  final String title;
  final String label;
  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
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
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: Form(
      key: _form,
      child: TextFormField(
        controller: _name,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.sentences,
        validator: Validators.required,
        onFieldSubmitted: (_) => _save(),
        decoration: InputDecoration(labelText: widget.label),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => context.pop<void>(),
        child: const Text('Cancel'),
      ),
      FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 42)),
        onPressed: _save,
        child: const Text('Save'),
      ),
    ],
  );
}
