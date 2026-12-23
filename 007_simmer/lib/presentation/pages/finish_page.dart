import 'package:simmer/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/cook_entry.dart';
import '../../domain/meal_plan.dart';
import '../../domain/recipe.dart';
import '../cubits/preferences_cubit.dart';
import '../cubits/timers_cubit.dart';
import '../formatting.dart';
import '../widgets/recipe_widgets.dart';

/// Rates a finished cook and writes it to the journal.
class FinishPage extends StatefulWidget {
  const FinishPage({
    super.key,
    required this.recipe,
    required this.servings,
    this.mealId,
  });

  final Recipe recipe;
  final int servings;
  final String? mealId;

  @override
  State<FinishPage> createState() => _FinishPageState();
}

class _FinishPageState extends State<FinishPage> {
  final _note = TextEditingController();
  int _rating = 0;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final journal = context.read<CollectionCubit<CookEntry>>();
    final meals = context.read<CollectionCubit<PlannedMeal>>();
    final timers = context.read<TimersCubit>();
    final now = Clock.now();
    for (final timer in [...timers.state]) {
      if (timer.id.startsWith('${widget.recipe.id}-')) timers.remove(timer.id);
    }
    context
      ..pop<void>()
      ..toast('Added to your journal');
    await journal.add(
      CookEntry(
        id: newId(),
        recipeId: widget.recipe.id,
        title: widget.recipe.title,
        cookedAt: now,
        servings: widget.servings,
        rating: _rating,
        note: _note.text.trim(),
      ),
    );
    final planned =
        meals.items.where((m) => m.id == widget.mealId).firstOrNull ??
        mealsOn(
          meals.items,
          now,
        ).where((m) => m.recipeId == widget.recipe.id && !m.cooked).firstOrNull;
    if (planned != null) await meals.update(planned.copyWith(cooked: true));
  }

  @override
  Widget build(BuildContext context) {
    final preferences = context.read<PreferencesCubit>().state;
    final stats = CookingStats.from(
      context.watch<CollectionCubit<CookEntry>>().items,
      Clock.now(),
      firstWeekday: preferences.firstWeekday,
    );
    final cook = stats.thisWeek + 1;
    return Scaffold(
      appBar: AppBar(automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        children: [
          Center(
            child: SizedBox.square(
              dimension: 190,
              child: RecipeArt(widget.recipe, radius: 95, scale: 0.72),
            ),
          ),
          const SizedBox(height: Gap.xl),
          Text(
            'Nicely done',
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: Gap.xs),
          Text(
            cook >= preferences.weeklyGoal
                ? '${countLabel(cook, 'cook')} this week. Goal reached.'
                : '${countLabel(cook, 'cook')} of '
                      '${preferences.weeklyGoal} this week.',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          Center(
            child: RatingStars(
              _rating.toDouble(),
              size: 44,
              onChanged: (v) => setState(() => _rating = v),
            ),
          ),
          const SizedBox(height: Gap.xl),
          TextField(
            controller: _note,
            minLines: 3,
            maxLines: 6,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Anything to remember for next time?',
            ),
          ),
          const SizedBox(height: Gap.lg),
          FilledButton(onPressed: _save, child: const Text('Save to journal')),
          TextButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Skip'),
          ),
        ],
      ),
    );
  }
}
