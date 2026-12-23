import 'package:simmer/core/core.dart';

import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/recipe_form_rows.dart';
import 'recipe_page.dart';

/// Writes a recipe. Editing someone else's recipe saves a personal copy.
class RecipeFormPage extends StatefulWidget {
  const RecipeFormPage({super.key, this.existing});

  final Recipe? existing;

  @override
  State<RecipeFormPage> createState() => _RecipeFormPageState();
}

class _RecipeFormPageState extends State<RecipeFormPage> {
  static const _looks = [
    ('pasta', 0xFFA63A2B),
    ('bowl', 0xFF5B9A3C),
    ('soup', 0xFFCFA52B),
    ('curry', 0xFFD4A017),
    ('pan', 0xFF3F7F5A),
    ('plate', 0xFFB5452C),
    ('fish', 0xFFC8644F),
    ('taco', 0xFFD97B29),
    ('ramen', 0xFF28527A),
    ('oats', 0xFF7D8F4E),
    ('loaf', 0xFFC98B45),
    ('cake', 0xFF5B3A2E),
    ('gnocchi', 0xFFB9772A),
    ('pie', 0xFF7A5A3A),
    ('toast', 0xFFC9A227),
    ('plums', 0xFF7A2E4E),
    ('pot', 0xFF5B3A2E),
  ];

  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.existing?.title);
  late final _summary = TextEditingController(text: widget.existing?.summary);
  late final _minutes = TextEditingController(
    text: widget.existing == null ? null : '${widget.existing!.minutes}',
  );
  late String _category = widget.existing?.category ?? 'Dinner';
  late String _difficulty = widget.existing?.difficulty ?? 'Easy';
  late String _art = widget.existing?.art ?? _looks.first.$1;
  late int _servings =
      widget.existing?.servings ??
      context.read<PreferencesCubit>().state.servings;
  late final Set<String> _tags = {...?widget.existing?.tags};
  late final List<IngredientDraft> _ingredients = [
    for (final i in widget.existing?.ingredients ?? const <Ingredient>[])
      IngredientDraft(i),
    if (widget.existing == null) IngredientDraft(),
  ];
  late final List<StepDraft> _steps = [
    for (final s in widget.existing?.steps ?? const <CookStep>[]) StepDraft(s),
    if (widget.existing == null) StepDraft(),
  ];

  @override
  void dispose() {
    _title.dispose();
    _summary.dispose();
    _minutes.dispose();
    for (final draft in _ingredients) {
      draft.dispose();
    }
    for (final draft in _steps) {
      draft.dispose();
    }
    super.dispose();
  }

  void _removeIngredient(int index) =>
      setState(() => _ingredients.removeAt(index).dispose());

  void _removeStep(int index) =>
      setState(() => _steps.removeAt(index).dispose());

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      context.toast('Some fields need attention');
      return;
    }
    final existing = widget.existing;
    final replaces = existing?.isMine ?? false;
    final recipe = Recipe(
      id: replaces ? existing!.id : newId(),
      title: _title.text.trim(),
      summary: _summary.text.trim(),
      category: _category,
      minutes: int.parse(_minutes.text.trim()),
      servings: _servings,
      difficulty: _difficulty,
      art: _art,
      color: _looks
          .firstWhere((l) => l.$1 == _art, orElse: () => _looks.first)
          .$2,
      tags: Recipe.allTags.where(_tags.contains).toList(),
      favourite: existing?.favourite ?? true,
      isMine: true,
      ingredients: [for (final d in _ingredients) d.value],
      steps: [for (final d in _steps) d.value],
      notes: existing?.notes ?? '',
    );
    final cubit = context.read<CollectionCubit<Recipe>>();
    final navigator = Navigator.of(context);
    if (replaces) {
      navigator.pop();
      await cubit.update(recipe);
    } else {
      final saving = cubit.add(recipe);
      navigator.pushReplacement<void, void>(
        MaterialPageRoute(builder: (_) => RecipePage(id: recipe.id)),
      );
      await saving;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.existing == null
            ? 'New recipe'
            : widget.existing!.isMine
            ? 'Edit recipe'
            : 'My version',
      ),
      actions: [TextButton(onPressed: _save, child: const Text('Save'))],
    ),
    body: Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LookPicker(
              looks: _looks,
              selected: _art,
              onSelected: (art) => setState(() => _art = art),
            ),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _title,
              validator: Validators.required,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: Gap.md),
            TextFormField(
              controller: _summary,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What makes it good?',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: Gap.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Gap.md,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minutes,
                    keyboardType: TextInputType.number,
                    validator: (v) => int.tryParse(v?.trim() ?? '') == null
                        ? 'Enter whole minutes'
                        : Validators.number(min: 1, max: 1440)(v),
                    decoration: const InputDecoration(
                      labelText: 'Total time',
                      suffixText: 'min',
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text('Servings', style: context.text.labelMedium),
                    QuantityStepper(
                      value: _servings,
                      max: 24,
                      onChanged: (v) => setState(() => _servings = v),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: Gap.lg),
            ChoiceChips<String>(
              values: Recipe.categories,
              selected: _category,
              onSelected: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: Gap.sm),
            ChoiceChips<String>(
              values: Recipe.difficulties,
              selected: _difficulty,
              onSelected: (v) => setState(() => _difficulty = v),
            ),
            SectionHeader(
              'Ingredients',
              actionLabel: 'Add',
              onAction: () =>
                  setState(() => _ingredients.add(IngredientDraft())),
            ),
            for (final (i, draft) in _ingredients.indexed)
              IngredientRow(
                key: ObjectKey(draft),
                draft: draft,
                onRemove: _ingredients.length == 1
                    ? null
                    : () => _removeIngredient(i),
              ),
            SectionHeader(
              'Method',
              actionLabel: 'Add',
              onAction: () => setState(() => _steps.add(StepDraft())),
            ),
            for (final (i, draft) in _steps.indexed)
              StepRow(
                key: ObjectKey(draft),
                number: i + 1,
                draft: draft,
                onRemove: _steps.length == 1 ? null : () => _removeStep(i),
              ),
            const SectionHeader('Tags'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final tag in Recipe.allTags)
                  FilterChip(
                    label: Text(
                      tag,
                      style: TextStyle(
                        color: _tags.contains(tag)
                            ? context.colors.onPrimary
                            : context.colors.onSurface,
                      ),
                    ),
                    selected: _tags.contains(tag),
                    onSelected: (on) =>
                        setState(() => on ? _tags.add(tag) : _tags.remove(tag)),
                  ),
              ],
            ),
            const SizedBox(height: Gap.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Save recipe'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
