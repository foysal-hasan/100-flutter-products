import 'package:forkful/core/core.dart';

import '../../domain/restaurant.dart';
import '../formatting.dart';
import 'food_art.dart';

class DishTile extends StatelessWidget {
  const DishTile({
    super.key,
    required this.dish,
    required this.color,
    required this.onAdd,
    this.inCart = 0,
    this.suitsDiet = true,
  });

  final Dish dish;
  final Color color;

  /// Null when the dish cannot be ordered.
  final VoidCallback? onAdd;
  final int inCart;

  /// Whether the dish fits the diet chosen in settings.
  final bool suitsDiet;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Opacity(
      opacity: dish.soldOut || !suitsDiet ? 0.45 : 1,
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Gap.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.lg,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Text(dish.name, style: context.text.titleMedium),
                    Text(
                      dish.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        text: usd(dish.price),
                        style: context.text.labelLarge,
                        children: [
                          TextSpan(text: '   ${dish.kcal} kcal', style: muted),
                        ],
                      ),
                    ),
                    if (dish.soldOut || dish.diets.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (dish.soldOut)
                              Pill('Sold out', color: context.colors.error)
                            else
                              for (final diet in dish.diets.take(2))
                                Pill(
                                  diet.label,
                                  color: const Color(0xFF3C8D40),
                                ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(
                width: 96,
                height: 96,
                child: FoodArt(
                  dish.art,
                  color: color,
                  radius: 18,
                  scale: 0.78,
                  child: Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _AddButton(
                        name: dish.name,
                        count: inCart,
                        onPressed: onAdd,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({
    required this.name,
    required this.count,
    required this.onPressed,
  });

  final String name;
  final int count;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    tooltip: 'Add $name',
    constraints: const BoxConstraints.tightFor(width: 32, height: 32),
    style: IconButton.styleFrom(
      padding: EdgeInsets.zero,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    onPressed: onPressed,
    icon: count == 0
        ? const Icon(Icons.add_rounded, size: 20)
        : Text(
            '$count',
            style: context.text.labelLarge?.copyWith(
              color: context.colors.onPrimary,
            ),
          ),
  );
}
