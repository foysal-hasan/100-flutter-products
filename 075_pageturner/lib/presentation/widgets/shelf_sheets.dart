import 'package:pageturner/core/core.dart';

import '../../domain/book.dart';
import '../library_context.dart';

/// Creates a shelf, or renames an [existing] one.
class ShelfForm extends StatefulWidget {
  const ShelfForm({super.key, this.existing, this.firstBookId});

  final Shelf? existing;
  final String? firstBookId;

  @override
  State<ShelfForm> createState() => _ShelfFormState();
}

class _ShelfFormState extends State<ShelfForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.store<Shelf>();
    final existing = widget.existing;
    existing == null
        ? cubit.add(
            Shelf(
              id: newId(),
              name: _name.text.trim(),
              bookIds: [?widget.firstBookId],
            ),
          )
        : cubit.update(existing.renamed(_name.text));
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          widget.existing == null ? 'New shelf' : 'Rename shelf',
          style: context.text.titleLarge,
        ),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.sentences,
          validator: (v) => Shelf.validateName(
            v,
            context.store<Shelf>().items,
            widget.existing?.id,
          ),
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'For rainy Sundays',
          ),
        ),
        const SizedBox(height: Gap.md),
        FilledButton(onPressed: _save, child: const Text('Save shelf')),
      ],
    ),
  );
}

/// Chooses the shelves a book stands on.
class ShelvesSheet extends StatelessWidget {
  const ShelvesSheet({super.key, required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('Shelves', style: context.text.titleLarge),
      const SizedBox(height: Gap.sm),
      for (final shelf in context.all<Shelf>())
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(shelf.name),
          value: shelf.bookIds.contains(bookId),
          onChanged: (_) =>
              context.store<Shelf>().update(shelf.toggled(bookId)),
        ),
      const SizedBox(height: Gap.sm),
      OutlinedButton.icon(
        onPressed: () =>
            context.sheet<void>((_) => ShelfForm(firstBookId: bookId)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New shelf'),
      ),
    ],
  );
}
