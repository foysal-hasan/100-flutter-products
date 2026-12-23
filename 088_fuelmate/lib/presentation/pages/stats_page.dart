import 'package:fuelmate/core/core.dart';

import '../../domain/costs.dart';
import '../../domain/fuel.dart';
import '../cubits/prefs_cubit.dart';
import '../cubits/vehicle_view.dart';
import '../widgets/common.dart';
import '../widgets/vehicle_scaffold.dart';

enum _Period {
  quarter('3 months', 3),
  half('6 months', 6),
  year('12 months', 12);

  const _Period(this.label, this.months);

  final String label;
  final int months;
}

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  _Period _period = _Period.half;

  @override
  Widget build(BuildContext context) => VehicleScaffold(
    builder: (context, view) {
      final prefs = context.prefs;
      final from = DateTime(view.now.year, view.now.month - _period.months + 1);
      final costs = view.costs.where((c) => !c.date.isBefore(from)).toList();
      final months = monthlyTotals(costs, view.now, months: _period.months);
      final total = totalOf(costs);
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          ChoiceChips<_Period>(
            values: _Period.values,
            selected: _period,
            labelOf: (p) => p.label,
            onSelected: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 18),
          if (costs.isEmpty)
            const EmptyState(
              icon: Icons.insights_rounded,
              title: 'Nothing to show yet',
              message: 'Costs you log appear here.',
            )
          else ...[
            Text(prefs.money(total), style: context.text.displaySmall),
            Text(
              '${prefs.money(total / _period.months)} a month on average',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            BarChart(
              height: 150,
              highlight: months.length - 1,
              format: _period == _Period.year
                  ? null
                  : (v) => v == 0 ? '' : prefs.money(v, decimals: 0),
              points: [
                for (final (month, cents) in months)
                  ChartPoint(
                    Fmt.pattern(
                      _period == _Period.year ? 'MMMMM' : 'MMM',
                      month,
                    ),
                    cents.toDouble(),
                  ),
              ],
            ),
            const SectionHeader('Where it goes'),
            _CategoryBreakdown(totals: byCategory(costs), total: total),
          ],
          _Economy(view: view, from: from),
        ],
      );
    },
  );
}

class _CategoryBreakdown extends StatelessWidget {
  const _CategoryBreakdown({required this.totals, required this.total});

  final Map<CostCategory, int> totals;
  final int total;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      children: [
        DonutChart(
          size: 112,
          thickness: 18,
          points: [
            for (final MapEntry(key: category, value: cents) in totals.entries)
              ChartPoint(
                category.label,
                cents.toDouble(),
                color: categoryColor(category),
              ),
          ],
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            children: [
              for (final MapEntry(key: category, value: cents)
                  in totals.entries.take(6))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3.5),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: categoryColor(category),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          category.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        context.prefs.money(cents, decimals: 0),
                        style: context.text.titleSmall,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Economy extends StatelessWidget {
  const _Economy({required this.view, required this.from});

  final VehicleView view;
  final DateTime from;

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final units = prefs.units;
    final fuel = view.vehicle.fuel;
    final segments = view.segments
        .where((s) => !s.to.date.isBefore(from))
        .toList();
    final average = averagePer100(segments);
    if (segments.length < 2 || average == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Text(
          'Log three full tanks to see the consumption trend.',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      );
    }
    final sorted = [...segments]..sort((a, b) => a.per100.compareTo(b.per100));
    final burned = segments.fold<double>(0, (sum, s) => sum + s.amount);
    String describe(FuelSegment s) =>
        '${units.consumption(s.per100, fuel)}, ${Fmt.dayMonth(s.to.date)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader('Consumption, ${units.consumptionUnit(fuel)}'),
        AppCard(
          child: LineChart(
            height: 130,
            values: [
              for (final s in segments)
                units.consumptionFromPer100(s.per100, fuel),
            ],
            labels: [
              Fmt.dayMonth(segments.first.to.date),
              Fmt.dayMonth(segments.last.to.date),
            ],
          ),
        ),
        const SizedBox(height: 12),
        FactCard(
          children: [
            FactRow('Average', units.consumption(average, fuel)),
            FactRow(
              'Best tank',
              describe(sorted.first),
              color: readable(context, goodColor),
            ),
            FactRow(
              'Thirstiest tank',
              describe(sorted.last),
              color: readable(context, warnColor),
            ),
            if (view.pace > 0)
              FactRow('Daily distance', units.distance(view.pace)),
            if (!fuel.isElectric)
              FactRow(
                'Tailpipe CO2',
                '${Fmt.number(burned * fuel.co2PerLitre)} kg',
              ),
          ],
        ),
      ],
    );
  }
}
