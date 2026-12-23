import 'package:pantrypal/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/insights.dart';
import '../../domain/pantry_event.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/event_row.dart';
import '../widgets/insight_charts.dart';
import '../widgets/product_settings.dart';
import 'history_page.dart';
import 'item_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final budget = context.select((PreferencesCubit c) => c.state.budget);
    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: CollectionView<PantryEvent>(
        empty: const EmptyState(
          icon: Icons.insights_rounded,
          title: 'Nothing to show yet',
          message: 'Use or add a few things and trends appear here.',
        ),
        builder: (context, events) {
          final now = Clock.now();
          final data = PantryInsights.from(events, now);
          final status = BudgetStatus.of(budget, data.thisMonth.bought, now);
          final recent = [...events]..sort((a, b) => b.at.compareTo(a.at));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
            children: [
              WasteCard(data: data),
              const SizedBox(height: Gap.md),
              _BudgetCard(status: status),
              const SectionHeader('Bought and thrown away'),
              MonthsChart(months: data.months),
              if (data.wasteByGroup.isNotEmpty) ...[
                const SectionHeader('Where it goes wrong'),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 14,
                    children: [
                      for (final e in data.wasteByGroup.entries.take(4))
                        ShareBar(
                          label: e.key.label,
                          value: context.money(e.value),
                          share: e.value / data.wastedTotal,
                        ),
                      const Divider(height: 8),
                      Text(
                        'Most often: ${data.wasteByReason.keys.first.toLowerCase()}. '
                        'Most expensive: ${data.mostWasted?.toLowerCase()}. '
                        'Try buying one less at a time.',
                        style: context.text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
              SectionHeader(
                'Lately',
                actionLabel: 'Full history',
                onAction: () => context.push<void>(const HistoryPage()),
              ),
              for (final e in recent.take(5))
                EventRow(
                  event: e,
                  onTap: e.itemId.isEmpty
                      ? null
                      : () => context.push<void>(ItemPage(id: e.itemId)),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.status});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => context.sheet<void>((_) => const BudgetSheet()),
    child: status.budget == 0
        ? Row(
            children: [
              Expanded(
                child: Text(
                  'Set a grocery budget',
                  style: context.text.titleMedium,
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.pattern('MMMM', Clock.now()),
                      style: context.text.titleMedium,
                    ),
                  ),
                  Text(
                    '${context.money(status.spent, whole: true)} of '
                    '${context.money(status.budget, whole: true)}',
                    style: context.text.titleSmall,
                  ),
                ],
              ),
              LinearProgressIndicator(
                minHeight: 9,
                borderRadius: BorderRadius.circular(9),
                color: status.isOver
                    ? context.colors.error
                    : context.colors.primary,
                backgroundColor: context.colors.outlineVariant,
                value: status.ratio.clamp(0.0, 1.0),
              ),
              Text(
                status.isOver
                    ? '${context.money(-status.left)} over budget'
                    : '${context.money(status.perDay)} a day for the next '
                          '${countLabel(status.daysLeft, 'day')}',
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
  );
}
