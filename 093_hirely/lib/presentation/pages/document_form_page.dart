import 'package:hirely/core/core.dart';

import '../../domain/document.dart';
import '../widgets/blocks.dart';
import '../widgets/form_fields.dart';

class DocumentFormPage extends StatefulWidget {
  const DocumentFormPage({super.key, required this.kind, this.document});

  final DocumentKind kind;
  final Document? document;

  @override
  State<DocumentFormPage> createState() => _DocumentFormPageState();
}

class _DocumentFormPageState extends State<DocumentFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.document?.name);
  late final _body = TextEditingController(text: widget.document?.body);

  @override
  void dispose() {
    _name.dispose();
    _body.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Document>>();
    final document = Document(
      id: widget.document?.id ?? newId(),
      kind: widget.kind,
      name: _name.text.trim(),
      body: _body.text.trim(),
      updated: DateTime.now(),
    );
    widget.document == null ? cubit.add(document) : cubit.update(document);
    context.pop<void>();
  }

  void _delete() {
    final document = widget.document!;
    final cubit = context.read<CollectionCubit<Document>>()
      ..remove(document.id);
    context
      ..undoToast('${document.name} deleted', () => cubit.add(document))
      ..pop<void>();
  }

  void _insert(String token) {
    final selection = _body.selection;
    final at = selection.isValid ? selection.start : _body.text.length;
    final end = selection.isValid ? selection.end : at;
    _body.value = TextEditingValue(
      text: _body.text.replaceRange(at, end, token),
      selection: TextSelection.collapsed(offset: at + token.length),
    );
  }

  @override
  Widget build(BuildContext context) => FormScaffold(
    title: widget.kind.label,
    formKey: _form,
    submitLabel: 'Save',
    onSubmit: _save,
    actions: [
      if (widget.document != null)
        IconButton(
          tooltip: 'Delete document',
          onPressed: _delete,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
    ],
    children: [
      TextFormField(
        controller: _name,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Name',
          hintText: 'Only you see this',
        ),
        validator: Validators.required,
      ),
      if (widget.kind == DocumentKind.letter)
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            const Muted('Placeholders are filled in when you apply.'),
            Wrap(
              spacing: 8,
              children: [
                for (final (label, token) in [
                  ('Company', '{company}'),
                  ('Role', '{role}'),
                  ('My name', '{name}'),
                ])
                  ActionChip(
                    avatar: const Icon(Icons.add_rounded, size: 16),
                    label: Text(label),
                    onPressed: () => _insert(token),
                  ),
              ],
            ),
          ],
        ),
      TextFormField(
        controller: _body,
        minLines: 14,
        maxLines: 40,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Write here'),
        validator: Validators.required,
      ),
    ],
  );
}
