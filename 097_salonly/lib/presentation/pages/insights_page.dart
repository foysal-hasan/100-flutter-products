import 'package:salonly/core/core.dart';

import '../../domain/insights.dart';
import '../salon.dart';
import 'artist_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 28;

  @override
  Widget build(BuildContext context) {
    final salon = Salon.watch(context);
    final data = SalonInsights(
      salon.visits,
      salon.artists,
      DateTime.now(),
      days: _days,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ChoiceChips<int>(
            values: const [7, 14, 28],
            selected: _days,
            labelOf: (d) => 'Last $d days',
            onSelected: (d) => setState(() => _days = d),
          ),
          const SizedBox(height: Gap.lg),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Revenue', style: context.text.bodyMedium),
                Text(money(data.revenue), style: context.text.displaySmall),
                Text(
                  '${data.completed.length} visits and ${money(data.tips)} in '
                  'tips',
                ),
                if (data.weekly.length > 1) ...[
                  const SizedBox(height: Gap.xl),
                  BarChart(
                    height: 150,
                    highlight: data.weekly.length - 1,
                    format: (v) => '\$${Fmt.compact(v)}',
                    points: [
                      for (final (start, cents) in data.weekly)
                        ChartPoint(Fmt.dayMonth(start), cents / 100),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gap.sm),
          Row(
            spacing: Gap.sm,
            children: [
              Expanded(
                child: StatTile(
                  label: 'Average visit',
                  value: money(data.averageTicket),
                ),
              ),
              Expanded(
                child: StatTile(
                  label: 'No-show rate',
                  value: Fmt.percent(data.noShowRate, decimals: 1),
                ),
              ),
            ],
          ),
          const SectionHeader('How full the chairs were'),
          Card(
            child: Column(
              children: [
                for (final a in salon.artists)
                  ListTile(
                    leading: Avatar(a.name, size: 40),
                    title: Row(
                      children: [
                        Expanded(child: Text(a.name)),
                        Text(
                          money(data.revenueOf(a.id)),
                          style: context.text.titleSmall,
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Row(
                        spacing: Gap.md,
                        children: [
                          Expanded(
                            child: LinearProgressIndicator(
                              value: data.utilisation(a).clamp(0.0, 1.0),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                              backgroundColor: context.colors.primary
                                  .withValues(alpha: 0.12),
                            ),
                          ),
                          Text(Fmt.percent(data.utilisation(a))),
                        ],
                      ),
                    ),
                    onTap: () => context.push<void>(ArtistPage(artistId: a.id)),
                  ),
              ],
            ),
          ),
          const SectionHeader('Best sellers'),
          for (final (i, (name, count, cents))
              in data.topServices.take(5).indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(
                '${i + 1}',
                style: context.text.headlineSmall?.copyWith(
                  color: context.colors.tertiary,
                ),
              ),
              title: Text(name),
              subtitle: Text('$count visits'),
              trailing: Text(money(cents), style: context.text.titleMedium),
            ),
        ],
      ),
    );
  }
}
