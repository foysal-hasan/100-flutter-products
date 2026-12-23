import 'package:cinelog/core/core.dart';

import '../../domain/film_list.dart';
import '../film_context.dart';

/// Creates a list, or edits an [existing] one.
class ListForm extends StatefulWidget {
  const ListForm({super.key, this.existing, this.firstFilmId});

  final FilmList? existing;
  final String? firstFilmId;

  @override
  State<ListForm> createState() => _ListFormState();
}

class _ListFormState extends State<ListForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _description = TextEditingController(
    text: widget.existing?.description,
  );
  late bool _isRanked = widget.existing?.isRanked ?? false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<FilmList>();
    final base =
        widget.existing ??
        FilmList(id: newId(), name: '', filmIds: [?widget.firstFilmId]);
    final next = base.copyWith(
      name: _name.text.trim(),
      description: _description.text.trim(),
      isRanked: _isRanked,
    );
    widget.existing == null ? cubit.add(next) : cubit.update(next);
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.existing == null ? 'New list' : 'Edit list',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          validator: Validators.required,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Best endings',
          ),
        ),
        const SizedBox(height: Gap.sm),
        TextFormField(
          controller: _description,
          maxLength: 80,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Description (optional)',
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Ranked'),
          subtitle: const Text('Shows positions; drag to reorder'),
          value: _isRanked,
          onChanged: (v) => setState(() => _isRanked = v),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _save, child: const Text('Save list')),
      ],
    ),
  );
}
