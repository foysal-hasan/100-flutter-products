import 'package:fastwindow/core/core.dart';

import '../../domain/intake.dart';
import '../widgets/fast_context.dart';
import '../widgets/layout.dart';
import '../widgets/timer_cards.dart';

/// Drinks of one day and the two weeks up to it.
class WaterPage extends StatelessWidget {
  const WaterPage({super.key, required this.day});

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final all = context.drinks;
    final drinks = all.where((d) => d.at.isSameDay(day)).toList()
      ..sort((a, b) => b.at.compareTo(a.at));
    final days = [
      for (var i = 13; i >= 0; i--) DateTime(day.year, day.month, day.day - i),
    ];
    final totals = [for (final d in days) waterOn(d, all)];
    final logged = totals.where((ml) => ml > 0).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(day.isSameDay(DateTime.now()) ? 'Water' : Fmt.weekday(day)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          WaterCard(day: day.isSameDay(DateTime.now()) ? null : day),
          const SectionHeader('Two weeks'),
          AppCard(
            child: Column(
              children: [
                MetricGrid(
                  columns: 2,
                  metrics: [
                    Metric(
                      label: 'Average',
                      value: logged.isEmpty
                          ? '--'
                          : prefs.waterUnit.format(
                              logged.reduce((a, b) => a + b) ~/ logged.length,
                            ),
                    ),
                    Metric(
                      label: 'Days at your goal',
                      value:
                          '${totals.where((ml) => ml >= prefs.waterGoal).length}',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                BarChart(
                  height: 130,
                  color: waterColor,
                  points: [
                    for (final (i, d) in days.indexed)
                      ChartPoint(
                        i.isOdd ? '${d.day}' : '',
                        totals[i].toDouble(),
                        color: totals[i] >= prefs.waterGoal
                            ? waterColor
                            : waterColor.withValues(alpha: 0.4),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SectionHeader('Drinks'),
          if (drinks.isEmpty)
            const AppCard(child: Text('No water logged on this day.')),
          for (final Drink drink in drinks)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.water_drop_rounded, color: waterColor),
              title: Text(prefs.waterUnit.format(drink.ml)),
              subtitle: Text(Fmt.time(drink.at)),
              trailing: IconButton(
                tooltip: 'Delete drink',
                onPressed: () =>
                    context.removeWithUndo<Drink>(drink, 'Drink deleted'),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ),
        ],
      ),
    );
  }
}
