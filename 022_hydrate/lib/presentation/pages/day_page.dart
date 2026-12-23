import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/boost_sheet.dart';
import '../widgets/drink_sheet.dart';
import '../widgets/drink_tile.dart';

/// One day in full, where missed drinks can be added later.
class DayPage extends StatelessWidget {
  const DayPage({super.key, required this.day});

  final DateTime day;

  Future<void> _add(BuildContext context) async {
    final drink = await context.sheet<Drink>((_) => DrinkSheet(day: day));
    if (drink != null && context.mounted) context.logDrink(drink, 'Drink');
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    final unit = context.unit;
    final drinks = book.on(day);
    final goal = book.goalOn(day);
    final total = book.totalOn(day);
    final boost = book.boostOn(day);
    final hours = List<double>.filled(8, 0);
    for (final drink in drinks) {
      hours[drink.at.hour ~/ 3] += book.hydration(drink);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(Fmt.pattern('EEEE d MMMM', day)),
        actions: [
          IconButton(
            tooltip: 'Adjust goal for this day',
            onPressed: () =>
                context.sheet<void>((_) => BoostSheet(boost: boost)),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add drink'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 96),
        children: [
          Row(
            children: [
              ProgressRing(
                value: total / goal,
                size: 116,
                child: Text(
                  Fmt.percent(total / goal),
                  style: context.text.titleLarge,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(unit.large(total), style: context.text.displaySmall),
                    Text(
                      'of ${unit.large(goal)}',
                      style: context.text.titleMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    if (boost.extra > 0) ...[
                      const SizedBox(height: Gap.sm),
                      Pill(
                        '+${unit.format(boost.extra)} goal',
                        color: context.colors.tertiary,
                        icon: Icons.local_fire_department_rounded,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          Row(
            spacing: Gap.md,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Caffeine',
                  value: '${book.caffeineOn(day)} mg',
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'Sugar from drinks',
                  value: '${book.sugarOn(day)} g',
                ),
              ),
            ],
          ),
          if (drinks.isNotEmpty) ...[
            const SectionHeader('Through the day'),
            AppCard(
              child: BarChart(
                height: 120,
                points: [
                  for (final (i, ml) in hours.indexed)
                    ChartPoint('${i * 3}'.padLeft(2, '0'), ml),
                ],
              ),
            ),
          ],
          SectionHeader('${drinks.length} drinks'),
          if (drinks.isEmpty)
            Text(
              'Nothing logged. Add what you remember.',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final drink in drinks) DrinkTile(drink),
        ],
      ),
    );
  }
}
