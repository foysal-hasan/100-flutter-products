import 'package:flutter/services.dart';
import 'package:hydrate/core/core.dart';

import '../../domain/hydration.dart';
import '../../domain/hydration_book.dart';
import '../../domain/rhythm.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/drink_mix.dart';
import 'awards_page.dart';
import 'caffeine_page.dart';
import 'goal_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  int _days = 7;

  Future<void> _export(HydrationBook book) async {
    await Clipboard.setData(ClipboardData(text: drinksCsv(book)));
    if (mounted) context.toast('${book.drinks.length} drinks copied as CSV');
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watchBook();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            tooltip: 'Copy as CSV',
            onPressed: book.drinks.isEmpty ? null : () => _export(book),
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: CollectionView<Drink>(
        empty: const EmptyState(
          icon: Icons.bar_chart_rounded,
          title: 'Nothing to analyse yet',
          message: 'Log a few days and patterns will show up here.',
        ),
        builder: (context, _) {
          final now = DateTime.now();
          final unit = context.unit;
          final days = book.lastDays(_days, now);
          final average = book.average(_days, now);
          final before = book.average(_days, daysBefore(now, _days));
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              ChoiceChips<int>(
                values: const [7, 14, 30],
                selected: _days,
                labelOf: (d) => '$d days',
                onSelected: (d) => setState(() => _days = d),
              ),
              const SizedBox(height: Gap.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily average',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            unit.large(average),
                            style: context.text.displaySmall,
                          ),
                        ),
                        if (before > 0)
                          Pill(
                            '${average >= before ? '+' : '-'}${unit.format((average - before).abs())}',
                            icon: average >= before
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                          ),
                      ],
                    ),
                    const SizedBox(height: Gap.lg),
                    BarChart(
                      height: 170,
                      highlight: _days == 7 ? 6 : null,
                      format: _days == 7 ? unit.axis : null,
                      points: [
                        for (final (i, (day, ml)) in days.indexed)
                          ChartPoint(
                            _days == 7
                                ? Fmt.pattern('E', day)
                                : i % (_days ~/ 5) == 0
                                ? '${day.day}'
                                : '',
                            ml.toDouble(),
                            color: ml >= book.goalOn(day)
                                ? null
                                : context.colors.primary.withValues(alpha: 1),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.md),
              _Links(book: book),
              const SectionHeader('By weekday'),
              _Weekdays(book: book),
              const SectionHeader('What you drink'),
              DrinkMix(book: book, days: _days),
            ],
          );
        },
      ),
    );
  }
}

class _Links extends StatelessWidget {
  const _Links({required this.book});

  final HydrationBook book;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final earned = awards(book).where((a) => a.earned).length;
    final active = activeCaffeine(book, now).round();
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _Link(
            icon: Icons.flag_outlined,
            title: 'Daily goal',
            detail: context.unit.large(book.baseGoalOn(now)),
            page: const GoalPage(),
          ),
          const Divider(indent: 56),
          _Link(
            icon: Icons.coffee_outlined,
            title: 'Caffeine',
            detail: active == 0
                ? 'None active right now'
                : '$active mg active right now',
            page: const CaffeinePage(),
          ),
          const Divider(indent: 56),
          _Link(
            icon: Icons.emoji_events_outlined,
            title: 'Awards',
            detail: '$earned earned',
            page: const AwardsPage(),
          ),
        ],
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const _Link({
    required this.icon,
    required this.title,
    required this.detail,
    required this.page,
  });

  final IconData icon;
  final String title;
  final String detail;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title),
    subtitle: Text(detail),
    trailing: const Icon(Icons.chevron_right_rounded),
    onTap: () => context.push<void>(page),
  );
}

class _Weekdays extends StatelessWidget {
  const _Weekdays({required this.book});

  final HydrationBook book;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final sums = List<int>.filled(7, 0);
    final counts = List<int>.filled(7, 0);
    for (var i = 1; i <= 42; i++) {
      final day = daysBefore(now, i);
      final total = book.totalOn(day);
      if (total == 0) continue;
      sums[day.weekday - 1] += total;
      counts[day.weekday - 1]++;
    }
    final means = [
      for (var i = 0; i < 7; i++) counts[i] == 0 ? 0 : sums[i] ~/ counts[i],
    ];
    final low = means.indexOf(means.reduce((a, b) => a < b ? a : b));
    final high = means.indexOf(means.reduce((a, b) => a > b ? a : b));
    String name(int i) => '${Fmt.pattern('EEEE', DateTime(2024, 1, i + 1))}s';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            means[high] == means[low]
                ? 'Your week is perfectly even'
                : '${name(high)} are your best, ${name(low)} run dry',
            style: context.text.titleSmall,
          ),
          const SizedBox(height: Gap.lg),
          BarChart(
            height: 120,
            highlight: high,
            points: [
              for (final (i, mean) in means.indexed)
                ChartPoint('MTWTFSS'[i], mean.toDouble()),
            ],
          ),
        ],
      ),
    );
  }
}
