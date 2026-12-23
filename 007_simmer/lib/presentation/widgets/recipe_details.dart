import 'package:simmer/core/core.dart';

import '../../domain/cook_entry.dart';
import '../../domain/recipe.dart';
import '../formatting.dart';

/// Time, difficulty and cook count, with tags underneath.
class RecipeFacts extends StatelessWidget {
  const RecipeFacts({super.key, required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context) {
    final cooked = context
        .watch<CollectionCubit<CookEntry>>()
        .items
        .where((e) => e.recipeId == recipe.id)
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.md,
      children: [
        AppCard(
          child: Row(
            children: [
              for (final (icon, value, label) in [
                (
                  Icons.schedule_rounded,
                  durationLabel(recipe.minutes),
                  'Total',
                ),
                (Icons.bar_chart_rounded, recipe.difficulty, 'Level'),
                (
                  Icons.local_fire_department_rounded,
                  cooked == 0 ? 'Not yet' : '$cooked times',
                  'Cooked',
                ),
              ])
                Expanded(
                  child: Column(
                    children: [
                      Icon(icon, color: context.colors.primary, size: 22),
                      const SizedBox(height: 4),
                      Text(value, style: context.text.titleSmall),
                      Text(
                        label,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (recipe.tags.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in recipe.tags)
                Pill(tag, color: context.colors.tertiary),
            ],
          ),
      ],
    );
  }
}

/// Ingredient that can be ticked off while gathering.
class IngredientLine extends StatelessWidget {
  const IngredientLine({
    super.key,
    required this.ingredient,
    required this.quantity,
    required this.ticked,
    required this.onTap,
  });

  final Ingredient ingredient;
  final String quantity;
  final bool ticked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        spacing: Gap.md,
        children: [
          Icon(
            ticked
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 22,
            color: ticked
                ? context.colors.tertiary
                : context.colors.outlineVariant,
          ),
          Expanded(
            child: Text(
              ingredient.name,
              style: context.text.bodyLarge?.copyWith(
                decoration: ticked ? TextDecoration.lineThrough : null,
                color: ticked ? context.colors.onSurfaceVariant : null,
              ),
            ),
          ),
          Text(
            quantity,
            style: context.text.titleMedium?.copyWith(
              color: context.colors.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class MethodStep extends StatelessWidget {
  const MethodStep({super.key, required this.number, required this.step});

  final int number;
  final CookStep step;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.lg,
      children: [
        SizedBox(
          width: 28,
          child: Text(
            '$number',
            style: context.text.headlineSmall?.copyWith(
              color: context.colors.primary,
              height: 1.1,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(step.text, style: context.text.bodyLarge),
              if (step.minutes > 0)
                Pill(
                  durationLabel(step.minutes),
                  icon: Icons.timer_outlined,
                  color: context.colors.tertiary,
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Past cooks of a recipe with ratings and notes.
class RecipeHistory extends StatelessWidget {
  const RecipeHistory({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context) {
    final entries =
        context
            .watch<CollectionCubit<CookEntry>>()
            .items
            .where((e) => e.recipeId == recipeId)
            .toList()
          ..sort((a, b) => b.cookedAt.compareTo(a.cookedAt));
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('When you cooked it'),
        for (final e in entries.take(5))
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dayLabel(e.cookedAt),
                        style: context.text.titleSmall,
                      ),
                      if (e.note.isNotEmpty)
                        Text(e.note, style: context.text.bodyMedium),
                    ],
                  ),
                ),
                if (e.rating > 0) RatingStars(e.rating.toDouble()),
              ],
            ),
          ),
      ],
    );
  }
}
