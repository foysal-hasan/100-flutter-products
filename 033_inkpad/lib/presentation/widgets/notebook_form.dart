import 'package:inkpad/core/core.dart';

import '../../domain/note.dart';
import 'note_visuals.dart';

class NotebookForm extends StatefulWidget {
  const NotebookForm({super.key, this.notebook});

  final Notebook? notebook;

  @override
  State<NotebookForm> createState() => _NotebookFormState();
}

class _NotebookFormState extends State<NotebookForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.notebook?.name);
  late final _description = TextEditingController(
    text: widget.notebook?.description,
  );
  late int _color = widget.notebook?.color ?? SwatchPicker.colors.first;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    if (Validators.required(value) case final error?) return error;
    final name = value!.trim().toLowerCase();
    final taken = context.read<CollectionCubit<Notebook>>().items.any(
      (n) => n.id != widget.notebook?.id && n.name.toLowerCase() == name,
    );
    return taken ? 'You already have a notebook with this name' : null;
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Notebook>>();
    final notebook = Notebook(
      id: widget.notebook?.id ?? newId(),
      name: _name.text.trim(),
      description: _description.text.trim(),
      color: _color,
    );
    widget.notebook == null ? cubit.add(notebook) : cubit.update(notebook);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.notebook == null ? 'New notebook' : 'Edit notebook',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          maxLength: 24,
          validator: _validate,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _description,
          maxLength: 60,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'What goes in here?'),
        ),
        const SizedBox(height: Gap.sm),
        SwatchPicker(
          value: _color,
          onChanged: (color) => setState(() => _color = color),
        ),
        const SizedBox(height: Gap.xl),
        FilledButton(onPressed: _save, child: const Text('Save notebook')),
      ],
    ),
  );
}
