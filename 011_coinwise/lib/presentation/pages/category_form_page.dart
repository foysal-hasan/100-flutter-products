import 'package:coinwise/core/core.dart';

import '../../domain/category.dart';
import '../books_context.dart';
import '../widgets/category_icon.dart';

/// Creates a category, or edits [category].
class CategoryFormPage extends StatefulWidget {
  const CategoryFormPage({super.key, this.category, this.isIncome = false});

  final Category? category;
  final bool isIncome;

  @override
  State<CategoryFormPage> createState() => _CategoryFormPageState();
}

class _CategoryFormPageState extends State<CategoryFormPage> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late String _icon = widget.category?.icon ?? 'tag';
  late int _color = widget.category?.color ?? CategoryPalette.colors.first;

  bool get _isIncome => widget.category?.isIncome ?? widget.isIncome;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final error = Validators.required(value);
    if (error != null) return error;
    final name = value!.trim().toLowerCase();
    final taken = context.readBooks().categories.any(
      (c) =>
          c.id != widget.category?.id &&
          c.isIncome == _isIncome &&
          c.name.toLowerCase() == name,
    );
    return taken ? 'You already have this category' : null;
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final cubit = context.read<CollectionCubit<Category>>();
    final category = Category(
      id: widget.category?.id ?? newId(),
      name: _name.text.trim(),
      icon: _icon,
      color: _color,
      isIncome: _isIncome,
      isArchived: widget.category?.isArchived ?? false,
    );
    final saved = await (widget.category == null
        ? cubit.add(category)
        : cubit.update(category));
    if (saved && mounted) context.pop<void>();
  }

  /// Categories with history can only be archived.
  Future<void> _remove({required bool inUse}) async {
    final cubit = context.read<CollectionCubit<Category>>();
    final category = widget.category!;
    final done = inUse
        ? await cubit.update(
            category.copyWith(isArchived: !category.isArchived),
          )
        : await cubit.remove(category.id);
    if (!done || !mounted) return;
    final what = !inUse
        ? 'deleted'
        : category.isArchived
        ? 'restored'
        : 'archived';
    context
      ..undoable(
        '${category.name} $what',
        () => inUse ? cubit.update(category) : cubit.add(category),
      )
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final category = widget.category;
    final inUse =
        category != null && context.watchBooks().categoryInUse(category.id);
    return Scaffold(
      appBar: AppBar(
        title: Text(category == null ? 'New category' : 'Edit category'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Center(
              child: CategoryIcon(
                Category(id: 'preview', name: '', icon: _icon, color: _color),
                size: 80,
              ),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              key: const ValueKey('name'),
              controller: _name,
              maxLength: 24,
              textCapitalization: TextCapitalization.sentences,
              validator: _validateName,
              decoration: InputDecoration(
                labelText: 'Name',
                helperText: _isIncome ? 'Income category' : 'Expense category',
              ),
            ),
            const SectionHeader('Colour'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final c in CategoryPalette.colors)
                  Semantics(
                    button: true,
                    selected: c == _color,
                    label: 'Colour ${CategoryPalette.colors.indexOf(c) + 1}',
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => _color = c),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Color(c),
                        child: c == _color
                            ? const Icon(
                                Icons.check_rounded,
                                color: Colors.white,
                                size: 20,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SectionHeader('Icon'),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final MapEntry(:key, value: icon)
                    in CategoryPalette.icons.entries)
                  Tooltip(
                    message: key,
                    child: Material(
                      color: key == _icon
                          ? Color(_color)
                          : context.colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(14),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => setState(() => _icon = key),
                        child: SizedBox.square(
                          dimension: 46,
                          child: Icon(
                            icon,
                            size: 21,
                            color: key == _icon
                                ? Colors.white
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Gap.xl),
            FilledButton(onPressed: _save, child: const Text('Save category')),
            if (category != null) ...[
              const SizedBox(height: Gap.sm),
              TextButton(
                onPressed: () => _remove(inUse: inUse),
                child: Text(
                  !inUse
                      ? 'Delete category'
                      : category.isArchived
                      ? 'Restore category'
                      : 'Archive category',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
