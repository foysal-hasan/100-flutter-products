import 'package:subtrack/core/core.dart';

import '../../domain/money.dart';
import '../../domain/spending.dart';
import '../../domain/subscription.dart';
import '../../domain/wallet.dart';
import '../tracker.dart';
import '../widgets/kit.dart';
import '../widgets/subscription_tile.dart';
import 'review_page.dart';

class InsightsPage extends StatefulWidget {
  const InsightsPage({super.key});

  @override
  State<InsightsPage> createState() => _InsightsPageState();
}

class _InsightsPageState extends State<InsightsPage> {
  bool _ahead = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Subscription>(
      empty: const EmptyState(
        icon: Icons.pie_chart_outline_rounded,
        title: 'Nothing to count yet',
        message: 'Add subscriptions to see where the money goes.',
      ),
      builder: (context, items) {
        final now = DateTime.now();
        final active = items.where((s) => s.isActive).toList()
          ..sort((a, b) => b.yearlyCost.compareTo(a.yearlyCost));
        final months = monthlyCharges(items, now, offset: _ahead ? 0 : -11);
        final rises = priceRises(items, now);
        final savings = sumMoney([
          for (final s in active) s.yearlyPlanSaving ?? 0,
          for (final s in unused(items, context.watchAll<UsageCheck>()))
            s.yearlyCost,
        ]);
        final kept = sumMoney(items.map((s) => s.savedSince(now)));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _Split(items: items),
            const SizedBox(height: 14),
            if (savings > 0)
              Notice(
                'You could save up to ${context.money(savings, decimals: 0)} a year. See how.',
                icon: Icons.savings_outlined,
                onTap: () => context.push<void>(const ReviewPage()),
              ),
            const SectionHeader('Money leaving each month'),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Last 12')),
                ButtonSegment(value: true, label: Text('Next 12')),
              ],
              selected: {_ahead},
              onSelectionChanged: (v) => setState(() => _ahead = v.first),
            ),
            const SizedBox(height: 14),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Text(
                    '${context.money(sumMoney(months.map((m) => m.$2)), decimals: 0)} in twelve months',
                    style: context.text.titleMedium,
                  ),
                  BarChart(
                    height: 150,
                    highlight: _ahead ? 0 : 11,
                    format: (v) => Fmt.compact(v.round()),
                    points: [
                      for (final (month, value) in months)
                        ChartPoint(Fmt.pattern('MMMMM', month), value),
                    ],
                  ),
                ],
              ),
            ),
            const SectionHeader('Most expensive'),
            ListCard(
              indent: 72,
              children: [
                for (final s in active.take(5))
                  SubscriptionTile(
                    subscription: s,
                    amount: s.yearlyCost,
                    caption:
                        '${context.money(s.currentPrice)} ${s.cycle.label.toLowerCase()}, per year',
                  ),
              ],
            ),
            if (rises.isNotEmpty) ...[
              const SectionHeader('Got more expensive'),
              ListCard(
                indent: 72,
                children: [
                  for (final r in rises)
                    SubscriptionTile(
                      subscription: r.subscription,
                      caption:
                          '${context.money(r.before)} a year ago, up ${Fmt.percent((r.after - r.before) / r.before)}',
                    ),
                ],
              ),
            ],
            if (kept > 0) ...[
              const SizedBox(height: 16),
              Notice(
                '${context.money(kept)} not spent since you cancelled',
                icon: Icons.celebration_outlined,
                color: const Color(0xFF16A34A),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _Split extends StatelessWidget {
  const _Split({required this.items});

  final List<Subscription> items;

  @override
  Widget build(BuildContext context) {
    final split =
        categorySplit(items).entries.where((e) => e.value > 0).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    final total = monthlyTotal(items);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        spacing: 18,
        children: [
          DonutChart(
            size: 176,
            thickness: 24,
            points: [
              for (final e in split)
                ChartPoint(e.key.label, e.value, color: Color(e.key.color)),
            ],
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.money(total * 12, decimals: 0),
                  style: context.text.titleLarge,
                ),
                Text(
                  'a year',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Column(
            spacing: 10,
            children: [
              for (final MapEntry(:key, :value) in split)
                Row(
                  spacing: 10,
                  children: [
                    Icon(
                      categoryIcon(key),
                      size: 18,
                      color: categoryTone(context, key),
                    ),
                    Expanded(child: Text(key.label)),
                    Text(
                      Fmt.percent(total <= 0 ? 0 : value / total),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    SizedBox(
                      width: 78,
                      child: Text(
                        context.money(value),
                        textAlign: TextAlign.end,
                        style: context.text.titleSmall,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
