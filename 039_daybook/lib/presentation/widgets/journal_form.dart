import 'package:daybook/core/core.dart';

import '../../domain/diary_entry.dart';

const _covers = [
  0xFF92400E,
  0xFF0F766E,
  0xFF7C3AED,
  0xFF9F1239,
  0xFF1E40AF,
  0xFF4D7C0F,
  0xFF44403C,
];

/// Creates a journal or edits [journal].
class JournalForm extends StatefulWidget {
  const JournalForm({super.key, this.journal});

  final Journal? journal;

  @override
  State<JournalForm> createState() => _JournalFormState();
}

class _JournalFormState extends State<JournalForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.journal?.name);
  late int _color = widget.journal?.color ?? _covers[3];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final taken = context.read<CollectionCubit<Journal>>().items.any(
      (j) =>
          j.id != widget.journal?.id &&
          j.name.toLowerCase() == value?.trim().toLowerCase(),
    );
    return Validators.required(value) ??
        (taken ? 'You already have this journal' : null);
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Journal>>();
    final journal = Journal(
      id: widget.journal?.id ?? newId(),
      name: _name.text.trim(),
      color: _color,
    );
    widget.journal == null ? cubit.add(journal) : cubit.update(journal);
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(
          widget.journal == null ? 'New journal' : 'Edit journal',
          style: context.text.titleLarge,
        ),
        TextFormField(
          controller: _name,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          validator: _validate,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        Wrap(
          children: [
            for (final (i, c) in _covers.indexed)
              IconButton(
                tooltip: 'Cover ${i + 1}',
                onPressed: () => setState(() => _color = c),
                icon: Icon(
                  c == _color ? Icons.check_circle_rounded : Icons.circle,
                  size: 32,
                  color: Color(c),
                ),
              ),
          ],
        ),
        FilledButton(onPressed: _save, child: const Text('Save journal')),
      ],
    ),
  );
}
