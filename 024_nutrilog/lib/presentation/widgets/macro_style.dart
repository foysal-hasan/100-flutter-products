import 'package:nutrilog/core/core.dart';

import '../../domain/nutrition.dart';
import '../../domain/user_prefs.dart';
import '../cubits/prefs_cubit.dart';

const proteinColor = Color(0xFFE5674C);
const carbsColor = Color(0xFFF0A92B);
const fatColor = Color(0xFF4C8DD9);

/// Compact `P 12 · C 30 · F 8 g` line.
String macroLine(Macros m) =>
    'P ${m.protein.round()} · C ${m.carbs.round()} · F ${m.fat.round()} g';

/// Concentric protein, carb and fat rings around the energy left.
class MacroRings extends StatelessWidget {
  const MacroRings({
    super.key,
    required this.eaten,
    required this.target,
    required this.left,
  });

  final Macros eaten;
  final Macros target;

  /// Remaining budget in kcal; negative when over.
  final int left;

  @override
  Widget build(BuildContext context) {
    final EnergyUnit unit = context.select((PrefsCubit c) => c.state.energy);
    return ProgressRing(
      size: 176,
      value: ratio(eaten.protein, target.protein),
      color: proteinColor,
      child: ProgressRing(
        size: 146,
        value: ratio(eaten.carbs, target.carbs),
        color: carbsColor,
        child: ProgressRing(
          size: 116,
          value: ratio(eaten.fat, target.fat),
          color: fatColor,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Fmt.number(unit.from(left.abs())),
                style: context.text.titleLarge,
              ),
              Text(
                left >= 0 ? '${unit.name} left' : '${unit.name} over',
                style: context.text.labelSmall?.copyWith(
                  color: left >= 0 ? null : context.colors.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MacroLegend extends StatelessWidget {
  const MacroLegend({super.key, required this.eaten, required this.target});

  final Macros eaten;
  final Macros target;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Gap.md,
    children: [
      for (final (label, value, goal, color) in [
        ('Protein', eaten.protein, target.protein, proteinColor),
        ('Carbs', eaten.carbs, target.carbs, carbsColor),
        ('Fat', eaten.fat, target.fat, fatColor),
      ])
        Row(
          spacing: Gap.sm,
          children: [
            Container(
              width: 4,
              height: 34,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: context.text.labelMedium),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${value.round()} / ${goal.round()} g',
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
    ],
  );
}

/// Single bar split into protein, carb and fat calories.
class MacroBar extends StatelessWidget {
  const MacroBar(this.macros, {super.key, this.height = 10});

  final Macros macros;
  final double height;

  @override
  Widget build(BuildContext context) {
    final parts = [
      (macros.protein * 4, proteinColor),
      (macros.carbs * 4, carbsColor),
      (macros.fat * 9, fatColor),
    ].where((p) => p.$1.round() > 0).toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: parts.isEmpty
            ? ColoredBox(
                color: context.colors.outlineVariant,
                child: const SizedBox.expand(),
              )
            : Row(
                spacing: 2,
                children: [
                  for (final (kcal, color) in parts)
                    Expanded(
                      flex: kcal.round(),
                      child: ColoredBox(
                        color: color,
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
