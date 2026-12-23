import 'package:simmer/core/core.dart';

import '../../domain/cookbook.dart';
import '../../domain/recipe.dart';
import '../formatting.dart';

/// Edits the private notes of a recipe.
class NotesSheet extends StatefulWidget {
  const NotesSheet({super.key, required this.recipe});

  final Recipe recipe;

  @override
  State<NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<NotesSheet> {
  late final _notes = TextEditingController(text: widget.recipe.notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _save() {
    context.read<CollectionCubit<Recipe>>().update(
      widget.recipe.copyWith(notes: _notes.text.trim()),
    );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Gap.lg,
    children: [
      Text('Your notes', style: context.text.headlineSmall),
      TextField(
        controller: _notes,
        autofocus: true,
        minLines: 4,
        maxLines: 8,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'Less salt, hotter oven, works with kale',
        ),
      ),
      SizedBox(
        width: double.infinity,
        child: FilledButton(onPressed: _save, child: const Text('Save notes')),
      ),
    ],
  );
}

/// Adds or removes a recipe from each cookbook.
class CookbookPicker extends StatelessWidget {
  const CookbookPicker({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Cookbook>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Cookbooks', style: context.text.headlineSmall),
        const SizedBox(height: Gap.sm),
        for (final book in cubit.items)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            secondary: CircleAvatar(
              backgroundColor: Color(book.color),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(book.name),
            subtitle: Text(countLabel(book.recipeIds.length, 'recipe')),
            value: book.recipeIds.contains(recipeId),
            onChanged: (_) => cubit.update(book.toggle(recipeId)),
          ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CircleAvatar(child: Icon(Icons.add_rounded)),
          title: const Text('New cookbook'),
          onTap: () => context.sheet<void>(
            (_) => CookbookSheet(firstRecipeId: recipeId),
          ),
        ),
      ],
    );
  }
}

/// Creates a cookbook, or renames and recolours [existing].
class CookbookSheet extends StatefulWidget {
  const CookbookSheet({super.key, this.existing, this.firstRecipeId});

  final Cookbook? existing;
  final String? firstRecipeId;

  @override
  State<CookbookSheet> createState() => _CookbookSheetState();
}

class _CookbookSheetState extends State<CookbookSheet> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late int _color = widget.existing?.color ?? Cookbook.colors.first;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Cookbook>>();
    final existing = widget.existing;
    existing == null
        ? cubit.add(
            Cookbook(
              id: newId(),
              name: _name.text.trim(),
              color: _color,
              recipeIds: [?widget.firstRecipeId],
            ),
          )
        : cubit.update(
            existing.copyWith(name: _name.text.trim(), color: _color),
          );
    context.pop<void>();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        Text(
          widget.existing == null ? 'New cookbook' : 'Edit cookbook',
          style: context.text.headlineSmall,
        ),
        TextFormField(
          controller: _name,
          autofocus: true,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            labelText: 'Name',
            hintText: 'Rainy days',
          ),
        ),
        Row(
          spacing: Gap.md,
          children: [
            for (final (i, color) in Cookbook.colors.indexed)
              Semantics(
                button: true,
                selected: color == _color,
                label: 'Colour ${i + 1}',
                child: GestureDetector(
                  onTap: () => setState(() => _color = color),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(color),
                    child: color == _color
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
              ),
          ],
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(onPressed: _save, child: const Text('Save')),
        ),
      ],
    ),
  );
}
