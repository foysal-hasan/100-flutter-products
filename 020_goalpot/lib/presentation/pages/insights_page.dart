import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../pots.dart';
import '../widgets/kit.dart';
import 'awards_page.dart';
import 'goal_detail_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _count = 6;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Entry>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing saved yet',
        message: 'Your first deposit starts the story.',
      ),
      builder: (context, entries) {
        final now = DateTime.now();
        final months = monthlySavings(entries, now, count: _count);
        final total = sumMoney(months.map((m) => m.$2));
        final best = months.reduce((a, b) => b.$2 > a.$2 ? b : a);
        final pots = context.watchPots();
        final active =
            pots.where((p) => p.goal.isActive && p.saved > 0).toList()
              ..sort((a, b) => b.saved.compareTo(a.saved));
        final list = awards(pots, entries, now);
        final earned = list.where((a) => a.isEarned).length;
        final symbol = context.prefs.symbol;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            ChoiceChips<int>(
              values: const [6, 12],
              selected: _count,
              labelOf: (c) => 'Last $c months',
              onSelected: (c) => setState(() => _count = c),
            ),
            const SizedBox(height: 14),
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You put aside',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    context.money(total),
                    style: context.text.headlineMedium,
                  ),
                  Text(
                    '${context.money(total / _count, decimals: 0)} a month, best in ${Fmt.pattern('MMMM', best.$1)}',
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  BarChart(
                    highlight: months.length - 1,
                    format: (v) => symbol + Fmt.compact(v.round()),
                    points: [
                      for (final (month, value) in months)
                        ChartPoint(
                          Fmt.pattern(_count > 6 ? 'MMMMM' : 'MMM', month),
                          value < 0 ? 0 : value,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Notice(
              '$earned of ${list.length} badges earned',
              icon: Icons.emoji_events_rounded,
              color: context.colors.tertiary,
              onTap: () => context.push<void>(const AwardsPage()),
            ),
            const SectionHeader('Where it is'),
            _Shares(pots: active),
            const SectionHeader('How it got there'),
            _Sources(sources: savingsBySource(entries)),
          ],
        );
      },
    ),
  );
}

class _Shares extends StatelessWidget {
  const _Shares({required this.pots});

  final List<GoalProgress> pots;

  @override
  Widget build(BuildContext context) {
    final total = sumMoney(pots.map((p) => p.saved));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 8),
      child: Column(
        children: [
          DonutChart(
            size: 156,
            thickness: 24,
            points: [
              for (final p in pots)
                ChartPoint(p.goal.name, p.saved, color: Color(p.goal.color)),
            ],
            center: Text(
              context.money(total, decimals: 0),
              style: context.text.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          for (final p in pots)
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => context.push<void>(GoalDetailPage(id: p.goal.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                child: Row(
                  spacing: 10,
                  children: [
                    Icon(
                      goalIcon(p.goal),
                      size: 18,
                      color: potTone(context, p.goal),
                    ),
                    Expanded(
                      child: Text(
                        p.goal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      context.money(p.saved, decimals: 0),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Sources extends StatelessWidget {
  const _Sources({required this.sources});

  final Map<EntrySource, double> sources;

  @override
  Widget build(BuildContext context) {
    final total = sumMoney(sources.values);
    final sorted = sources.entries.where((e) => e.value > 0).toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListCard(
      children: [
        for (final MapEntry(:key, :value) in sorted)
          InfoRow(
            label: key.label,
            value:
                '${context.money(value)} · ${Fmt.percent(total <= 0 ? 0 : value / total, decimals: value / total < 0.1 ? 1 : 0)}',
          ),
      ],
    );
  }
}
