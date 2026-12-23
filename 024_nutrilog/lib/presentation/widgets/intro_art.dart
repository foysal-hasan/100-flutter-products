import 'package:nutrilog/core/core.dart';

import 'food_badge.dart';
import 'macro_style.dart';

/// A plate inside the three macro rings.
class PlateRingsArt extends StatelessWidget {
  const PlateRingsArt({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => _Panel(
    padding: compact ? 14 : 28,
    child: const ProgressRing(
      size: 280,
      thickness: 18,
      value: 0.82,
      color: proteinColor,
      child: ProgressRing(
        size: 232,
        thickness: 18,
        value: 0.64,
        color: carbsColor,
        child: ProgressRing(
          size: 184,
          thickness: 18,
          value: 0.5,
          color: fatColor,
          child: PlateArt(0xFF65A30D, size: 128, seed: 5),
        ),
      ),
    ),
  );
}

/// Three planned plates flowing into a shopping list.
class PlanArt extends StatelessWidget {
  const PlanArt({super.key});

  @override
  Widget build(BuildContext context) => _Panel(
    padding: 24,
    child: SizedBox(
      width: 290,
      child: Column(
        spacing: 14,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PlateArt(0xFFE08A1E, size: 86, seed: 2),
              PlateArt(0xFFE5674C, size: 86, seed: 4),
              PlateArt(0xFF5B8DEF, size: 86, seed: 7),
            ],
          ),
          for (final (category, name, grams, done) in const [
            ('Protein', 'Salmon fillet', '280 g', true),
            ('Vegetables', 'Broccoli', '260 g', false),
            ('Grains', 'Rolled oats', '120 g', false),
          ])
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: context.colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  FoodBadge(category, size: 36),
                  const SizedBox(width: 12),
                  Expanded(child: Text(name, style: context.text.titleSmall)),
                  Text(grams, style: context.text.bodyMedium),
                  const SizedBox(width: 10),
                  Icon(
                    done
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: context.colors.primary,
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
  );
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child, required this.padding});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(28),
    ),
    child: Center(
      child: FittedBox(
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    ),
  );
}
