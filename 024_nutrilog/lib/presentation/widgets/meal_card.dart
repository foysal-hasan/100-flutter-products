import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/recipe.dart';
import '../cubits/prefs_cubit.dart';
import '../pages/add_to_meal_page.dart';
import 'entry_sheet.dart';
import 'macro_style.dart';

class MealCard extends StatelessWidget {
  const MealCard({
    super.key,
    required this.meal,
    required this.date,
    required this.entries,
  });

  final Meal meal;
  final DateTime date;
  final List<FoodEntry> entries;

  List<FoodEntry> _copies(List<FoodEntry> from, DateTime day) => [
    for (final e in from) e.copyTo(id: newId(), date: day, meal: meal),
  ];

  void _repeatYesterday(BuildContext context) {
    final previous = addDays(date, -1);
    final items = [
      for (final e in context.read<CollectionCubit<FoodEntry>>().items)
        if (e.meal == meal && e.date.isSameDay(previous)) e,
    ];
    if (items.isEmpty) {
      context.toast(
        'Nothing logged for ${meal.label.toLowerCase()} the day before',
      );
      return;
    }
    context.logEntries(
      _copies(items, date),
      '${items.length} items copied from the day before',
    );
  }

  Future<void> _copyTo(BuildContext context) async {
    final today = DateTime.now().dateOnly;
    final day = await showDatePicker(
      context: context,
      helpText: 'Copy ${meal.label.toLowerCase()} to',
      initialDate: addDays(date, 1),
      firstDate: addDays(today, -30),
      lastDate: addDays(today, 14).isAfter(addDays(date, 1))
          ? addDays(today, 14)
          : addDays(date, 1),
    );
    if (day == null || !context.mounted) return;
    context.logEntries(
      _copies(entries, day.add(const Duration(hours: 12))),
      '${meal.label} copied to ${Fmt.dayMonth(day)}',
    );
  }

  void _clear(BuildContext context) {
    final cubit = context.read<CollectionCubit<FoodEntry>>();
    for (final e in entries) {
      cubit.remove(e.id);
    }
    context.undoToast(
      '${meal.label} cleared',
      () => entries.forEach(cubit.add),
    );
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.fromLTRB(16, 4, 4, 6),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(meal.label, style: context.text.titleMedium)),
            if (entries.isNotEmpty)
              Text(
                context.energy(totalMacros(entries).calories),
                style: context.text.labelLarge,
              ),
            PopupMenuButton<VoidCallback>(
              tooltip: '${meal.label} options',
              icon: const Icon(Icons.more_horiz_rounded),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: () => _repeatYesterday(context),
                  child: const Text('Repeat the day before'),
                ),
                if (entries.isNotEmpty) ...[
                  PopupMenuItem(
                    value: () => context.sheet<void>(
                      (_) => _SaveMealSheet(meal: meal, entries: entries),
                    ),
                    child: const Text('Save as a meal'),
                  ),
                  PopupMenuItem(
                    value: () => _copyTo(context),
                    child: const Text('Copy to another day'),
                  ),
                  PopupMenuItem(
                    value: () => _clear(context),
                    child: const Text('Clear'),
                  ),
                ],
              ],
            ),
            IconButton(
              tooltip: 'Add to ${meal.label.toLowerCase()}',
              color: context.colors.primary,
              onPressed: () =>
                  context.push<void>(AddToMealPage(meal: meal, date: date)),
              icon: const Icon(Icons.add_circle_rounded),
            ),
          ],
        ),
        for (final entry in entries)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.only(right: 12),
            onTap: () => context.sheet<void>((_) => EntrySheet(entry)),
            title: Text(
              entry.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.bodyLarge,
            ),
            subtitle: Text(
              [
                if (entry.grams > 0) '${entry.grams} g',
                macroLine(entry.macros),
              ].join(' · '),
            ),
            trailing: Text(
              context.energy(entry.macros.calories),
              style: context.text.titleSmall,
            ),
          ),
      ],
    ),
  );
}

class _SaveMealSheet extends StatefulWidget {
  const _SaveMealSheet({required this.meal, required this.entries});

  final Meal meal;
  final List<FoodEntry> entries;

  @override
  State<_SaveMealSheet> createState() => _SaveMealSheetState();
}

class _SaveMealSheetState extends State<_SaveMealSheet> {
  late final _name = TextEditingController(
    text: 'My ${widget.meal.label.toLowerCase()}',
  );
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Save as a meal', style: context.text.titleLarge),
        const SizedBox(height: Gap.xs),
        Text(widget.entries.map((e) => e.name).join(', ')),
        const SizedBox(height: Gap.lg),
        TextFormField(
          controller: _name,
          validator: Validators.required,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Name'),
        ),
        const SizedBox(height: Gap.lg),
        FilledButton(
          onPressed: () {
            if (!_form.currentState!.validate()) return;
            context.read<CollectionCubit<SavedMeal>>().add(
              SavedMeal(
                id: newId(),
                name: _name.text.trim(),
                items: widget.entries,
              ),
            );
            context
              ..pop<void>()
              ..toast('Find it under Meals when you add food');
          },
          child: const Text('Save meal'),
        ),
      ],
    ),
  );
}
