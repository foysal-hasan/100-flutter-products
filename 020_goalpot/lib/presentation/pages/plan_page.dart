import 'package:goalpot/core/core.dart';

import '../../domain/goal.dart';
import '../../domain/insights.dart';
import '../../domain/money.dart';
import '../../domain/rule.dart';
import '../pots.dart';
import '../widgets/pot_jar.dart';
import 'goal_detail_page.dart';
import 'order_page.dart';

enum _PlanSort {
  deadline('Finish line'),
  behind('Most behind'),
  need('Needs most');

  const _PlanSort(this.label);

  final String label;
}

/// All finish lines on one timeline, and whether the monthly amount adds up.
class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  _PlanSort _sort = _PlanSort.deadline;

  /// Days between the deadline and the projected finish; positive is late.
  static int _delay(GoalProgress p) =>
      p.projected == null ? 99999 : daysBetween(p.goal.deadline, p.projected!);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Finish lines'),
      actions: [
        IconButton(
          tooltip: 'Order of pots',
          onPressed: () => context.push<void>(const OrderPage()),
          icon: const Icon(Icons.low_priority_rounded),
        ),
        const SizedBox(width: 4),
      ],
    ),
    body: CollectionView<Goal>(
      empty: const EmptyState(
        icon: Icons.flag_outlined,
        title: 'No finish lines yet',
        message: 'Start a pot and pick a date.',
      ),
      builder: (context, _) {
        final pots =
            context
                .watchPots()
                .where((p) => p.goal.isActive && !p.isComplete)
                .toList()
              ..sort(
                (a, b) => switch (_sort) {
                  _PlanSort.deadline => a.goal.deadline.compareTo(
                    b.goal.deadline,
                  ),
                  _PlanSort.behind => _delay(b).compareTo(_delay(a)),
                  _PlanSort.need => b.neededPerMonth.compareTo(
                    a.neededPerMonth,
                  ),
                },
              );
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _Balance(pots: pots),
            const SizedBox(height: 14),
            ChoiceChips<_PlanSort>(
              values: _PlanSort.values,
              selected: _sort,
              labelOf: (s) => s.label,
              onSelected: (s) => setState(() => _sort = s),
            ),
            const SizedBox(height: 14),
            if (pots.isEmpty)
              const EmptyState(
                icon: Icons.celebration_outlined,
                title: 'Every pot is full',
              ),
            for (final (i, p) in pots.indexed)
              _Stop(progress: p, isLast: i == pots.length - 1),
          ],
        );
      },
    ),
  );
}

class _Balance extends StatelessWidget {
  const _Balance({required this.pots});

  final List<GoalProgress> pots;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final need = sumMoney(pots.map((p) => p.neededPerMonth));
    final auto = sumMoney(context.watchAll<SaveRule>().map((r) => r.monthly));
    final past = monthlySavings(
      context.watchAll<Entry>(),
      now,
      count: 4,
    ).take(3).map((m) => m.$2);
    final average = roundCents(sumMoney(past) / 3);
    final short = roundCents(need - average);
    final late = pots.where((p) => !p.isOnTrack).length;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          Text(
            short > 0
                ? '${context.money(short, decimals: 0)} a month short'
                : late > 0
                ? late == 1
                      ? 'You save enough, but one pot gets too little'
                      : 'You save enough, but $late pots get too little'
                : 'Your saving covers every date',
            style: context.text.titleLarge,
          ),
          for (final (label, value, color) in [
            ('Needed for all dates', need, context.colors.primary),
            ('You save on average', average, context.colors.tertiary),
            ('Of that automatic', auto, const Color(0xFF0D9488)),
          ])
            Column(
              spacing: 5,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label)),
                    Text(
                      context.money(value, decimals: 0),
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
                LinearProgressIndicator(
                  value: need <= 0
                      ? 0
                      : (value / (need > average ? need : average)).clamp(
                          0.0,
                          1.0,
                        ),
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(7),
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.14),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// One pot on the timeline with target and projected date.
class _Stop extends StatelessWidget {
  const _Stop({required this.progress, required this.isLast});

  final GoalProgress progress;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final p = progress;
    final tone = potTone(context, p.goal);
    final projected = p.projected;
    final delay = projected == null
        ? null
        : daysBetween(p.goal.deadline, projected);
    final verdict = switch (delay) {
      null => 'No deposits yet',
      <= 0 => 'On track for ${Fmt.date(projected!)}',
      < 60 => '$delay days late at this pace',
      _ => '${(delay / 30.44).round()} months late at this pace',
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SizedBox(
            width: 46,
            child: Column(
              children: [
                Text(
                  Fmt.pattern('MMM', p.goal.deadline).toUpperCase(),
                  style: context.text.labelSmall?.copyWith(
                    color: tone,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  Fmt.pattern('yy', p.goal.deadline),
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: isLast
                          ? Colors.transparent
                          : context.colors.outlineVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                padding: const EdgeInsets.all(14),
                onTap: () => context.push<void>(GoalDetailPage(id: p.goal.id)),
                child: Row(
                  spacing: 12,
                  children: [
                    PotJar(progress: p, height: 58),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 3,
                        children: [
                          Text(
                            p.goal.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                          Text(
                            '${context.money(p.neededPerMonth, decimals: 0)} a month needed',
                            style: context.text.bodySmall,
                          ),
                          Text(
                            verdict,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelMedium?.copyWith(
                              color: p.isOnTrack
                                  ? context.colors.primary
                                  : context.colors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
