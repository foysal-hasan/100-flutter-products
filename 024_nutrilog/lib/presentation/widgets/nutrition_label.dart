import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../cubits/prefs_cubit.dart';
import 'macro_style.dart';

/// Energy, macro split and the full list of nutrients.
class NutritionLabel extends StatelessWidget {
  const NutritionLabel({super.key, required this.macros});

  final Macros macros;

  @override
  Widget build(BuildContext context) {
    String grams(double v) => '${v.toStringAsFixed(v >= 10 ? 0 : 1)} g';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.energy(macros.calories),
            style: context.text.displaySmall,
          ),
          const SizedBox(height: Gap.md),
          MacroBar(macros, height: 12),
          const SizedBox(height: Gap.sm),
          _Line('Protein', grams(macros.protein), dot: proteinColor),
          _Line('Carbs', grams(macros.carbs), dot: carbsColor),
          _Line('Sugar', grams(macros.sugar), inset: true),
          _Line('Fibre', grams(macros.fiber), inset: true),
          _Line('Fat', grams(macros.fat), dot: fatColor),
          _Line('Sodium', '${macros.sodium.round()} mg', last: true),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(
    this.label,
    this.value, {
    this.dot,
    this.inset = false,
    this.last = false,
  });

  final String label;
  final String value;
  final Color? dot;
  final bool inset;
  final bool last;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(bottom: BorderSide(color: context.colors.outlineVariant)),
    ),
    child: Row(
      children: [
        SizedBox(
          width: 22,
          child: dot == null
              ? null
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(Icons.circle, size: 11, color: dot),
                ),
        ),
        Expanded(
          child: Text(
            label,
            style: inset
                ? context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  )
                : context.text.bodyLarge,
          ),
        ),
        Text(
          value,
          style: inset ? context.text.bodyMedium : context.text.titleSmall,
        ),
      ],
    ),
  );
}
