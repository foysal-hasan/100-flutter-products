import 'package:parkspot/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/pricing.dart';
import '../../domain/session.dart';

enum _Period {
  month('30 days', 30),
  quarter('90 days', 90),
  halfYear('6 months', 183);

  const _Period(this.label, this.days);

  final String label;
  final int days;
}

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  _Period _period = _Period.quarter;

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final from = DateTime.now().subtract(Duration(days: _period.days));
    final sessions = context
        .watch<CollectionCubit<ParkingSession>>()
        .items
        .where((s) => s.start.isAfter(from));
    final data = ParkingInsights.of(sessions);
    final busiest = data.busiestWeekday;
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          ChoiceChips<_Period>(
            values: _Period.values,
            selected: _period,
            labelOf: (p) => p.label,
            onSelected: (p) => setState(() => _period = p),
          ),
          const SizedBox(height: 18),
          if (busiest == null)
            const EmptyState(
              icon: Icons.insights_rounded,
              title: 'No visits in this period',
              message: 'Choose a longer one.',
            )
          else ...[
            Text(money(data.spentCents), style: context.text.displaySmall),
            Text(
              '${data.visits} visits, ${spanLabel(data.averageStay)} on average',
              style: context.text.bodyLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (data.passSavingsCents > 0) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.colors.tertiary.withValues(alpha: 0.24),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.confirmation_number_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Your passes covered '
                        '${money(data.passSavingsCents)} of parking.',
                        style: context.text.titleSmall,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SectionHeader('Where it went'),
            for (final (i, MapEntry(key: name, value: cents))
                in data.centsByLot.entries.indexed)
              _LotBar(
                name: name,
                cents: cents,
                share: data.spentCents == 0 ? 0 : cents / data.spentCents,
                color: DonutChart.palette[i % DonutChart.palette.length],
              ),
            const SectionHeader('Days you park'),
            BarChart(
              height: 130,
              highlight: busiest - 1,
              format: (v) => v == 0 ? '' : v.toInt().toString(),
              points: [
                for (final (i, visits) in data.visitsByWeekday.indexed)
                  ChartPoint(_weekdays[i].substring(0, 3), visits.toDouble()),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${_weekdays[busiest - 1]} is your busiest day. Booking ahead '
              'keeps the price and holds the bay.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LotBar extends StatelessWidget {
  const _LotBar({
    required this.name,
    required this.cents,
    required this.share,
    required this.color,
  });

  final String name;
  final int cents;
  final double share;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(name, style: context.text.titleSmall)),
            Text(
              '${money(cents)}  ${Fmt.percent(share)}',
              style: context.text.titleSmall,
            ),
          ],
        ),
        const SizedBox(height: 6),
        LinearProgressIndicator(
          value: share,
          minHeight: 8,
          borderRadius: BorderRadius.circular(8),
          color: color,
          backgroundColor: color.withValues(alpha: 0.14),
        ),
      ],
    ),
  );
}
