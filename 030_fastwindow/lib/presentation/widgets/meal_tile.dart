import 'package:fastwindow/core/core.dart';

import '../../domain/intake.dart';
import '../pages/meal_sheet.dart';
import 'fast_context.dart';
import 'layout.dart';

class MealTile extends StatelessWidget {
  const MealTile({super.key, required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final duringFast = isInsideFast(meal, context.fasts, DateTime.now());
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InfoRow(
        leading: TintedIcon(
          mealIcon(meal.kind),
          color: duringFast ? context.colors.error : context.colors.tertiary,
        ),
        title: meal.title,
        subtitle: [
          Fmt.time(meal.at),
          if (duringFast) 'during a fast',
          if (meal.note.isNotEmpty) meal.note,
        ].join(', '),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.sheet<void>((_) => MealSheet(meal: meal)),
      ),
    );
  }
}

IconData mealIcon(MealKind kind) => switch (kind) {
  MealKind.meal => Icons.restaurant_rounded,
  MealKind.snack => Icons.cookie_outlined,
  MealKind.drink => Icons.coffee_rounded,
};
