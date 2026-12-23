import 'package:flutter/services.dart';
import 'package:sleepwell/core/core.dart';

import '../../domain/analysis.dart';
import '../../domain/night.dart';
import '../cubits/sleep_cubits.dart';
import '../widgets/sleep_bars.dart';
import 'debt_page.dart';
import 'factors_page.dart';
import 'week_page.dart';
import '../widgets/moon.dart';

class TrendsPage extends StatefulWidget {
  const TrendsPage({super.key});

  @override
  State<TrendsPage> createState() => _TrendsPageState();
}

class _TrendsPageState extends State<TrendsPage> {
  int _count = 7;

  Future<void> _export(List<Night> nights) async {
    await Clipboard.setData(ClipboardData(text: nightsCsv(nights)));
    if (mounted) context.toast('${nights.length} nights copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final all = context.watchNights();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trends'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: all.isEmpty ? null : () => _export(all),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: CollectionView<Night>(
        empty: const EmptyState(
          icon: Icons.show_chart_rounded,
          title: 'Log a night to see trends',
        ),
        builder: (context, _) {
          final goal = context.plan.goalHours;
          final nights = all.take(_count).toList().reversed.toList();
          final mean = Duration(
            minutes: average(nights.map((n) => n.asleep.inMinutes)).round(),
          );
          final jetlag = socialJetlag(nights, context.plan);
          final tiles = [
            (
              'Average score',
              '${average(nights.map((n) => n.scoreFor(goal))).round()}',
            ),
            (
              'Efficiency',
              Fmt.percent(average(nights.map((n) => n.efficiency))),
            ),
            ('Bedtime varies by', '± ${bedtimeVariation(nights)} min'),
            (
              'Free-day shift',
              jetlag == null ? 'Too few nights' : '${jetlag.abs()} min',
            ),
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ChoiceChips<int>(
                values: const [7, 14, 28],
                selected: _count,
                labelOf: (n) => '$n nights',
                onSelected: (n) => setState(() => _count = n),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Average sleep',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Text(hoursMinutes(mean), style: context.text.displaySmall),
                    const SizedBox(height: Gap.lg),
                    SleepBars(nights: nights),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              for (var i = 0; i < tiles.length; i += 2) ...[
                Row(
                  spacing: Gap.md,
                  children: [
                    for (final (label, value) in tiles.skip(i).take(2))
                      Expanded(
                        child: StatTile(label: label, value: value),
                      ),
                  ],
                ),
                const SizedBox(height: Gap.md),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sleep score', style: context.text.titleMedium),
                    const SizedBox(height: Gap.lg),
                    LineChart(
                      height: 110,
                      color: context.amber,
                      values: [
                        for (final n in nights) n.scoreFor(goal).toDouble(),
                      ],
                      labels: [
                        Fmt.dayMonth(nights.first.wakeTime),
                        Fmt.dayMonth(nights.last.wakeTime),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              const _Links(),
            ],
          );
        },
      ),
    );
  }
}

class _Links extends StatelessWidget {
  const _Links();

  @override
  Widget build(BuildContext context) {
    final debt = context.watchDebt();
    final nights = context.watchNights();
    final effects = factorEffects(nights, context.plan.goalHours).length;
    final links = [
      (
        Icons.science_outlined,
        'What affects your sleep',
        '$effects patterns found',
        const FactorsPage() as Widget,
      ),
      (
        Icons.hourglass_bottom_rounded,
        'Sleep debt',
        hoursMinutes(Duration(minutes: debt)),
        const DebtPage(),
      ),
      (
        Icons.calendar_view_week_rounded,
        'Weekly report',
        'Compare week by week',
        WeekPage(day: nights.first.wakeTime),
      ),
    ];
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          for (final (i, (icon, title, detail, page)) in links.indexed) ...[
            if (i > 0) const Divider(indent: 56),
            ListTile(
              leading: Icon(icon, color: context.colors.primary),
              title: Text(title),
              subtitle: Text(detail),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push<void>(page),
            ),
          ],
        ],
      ),
    );
  }
}
