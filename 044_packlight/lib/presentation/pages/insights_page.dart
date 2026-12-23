import 'package:packlight/core/core.dart';

import '../../domain/insights.dart';
import '../../domain/trip.dart';
import '../pack_context.dart';
import 'trip_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Insights')),
    body: CollectionView<Trip>(
      builder: (context, trips) {
        final insights = PackingInsights(trips, DateTime.now());
        if (insights.finished.isEmpty) {
          return const EmptyState(
            icon: Icons.insights_rounded,
            title: 'Come back after a trip',
            message: 'Review what you used and see how much lighter you get.',
          );
        }
        return _Insights(insights);
      },
    ),
  );
}

class _Insights extends StatelessWidget {
  const _Insights(this.insights);

  final PackingInsights insights;

  @override
  Widget build(BuildContext context) {
    final unit = context.unit;
    final share = insights.usedShare;
    final recent = insights.finished.length > 6
        ? insights.finished.sublist(insights.finished.length - 6)
        : insights.finished;
    final error = insights.estimateError;
    final byCategory = insights.gramsByCategory;
    final total = byCategory.values.fold(0, (sum, g) => sum + g);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (share != null)
          AppCard(
            child: Row(
              children: [
                ProgressRing(
                  value: share,
                  size: 104,
                  thickness: 13,
                  child: Text(
                    Fmt.percent(share),
                    style: context.text.titleLarge,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'of what you pack gets used',
                        style: context.text.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${unit.large(insights.wastedGrams)} carried for '
                        'nothing so far',
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: StatTile(
                icon: Icons.scale_rounded,
                label: 'Average load',
                value: unit.large(insights.averageGrams),
              ),
            ),
            Expanded(
              child: StatTile(
                icon: Icons.balance_rounded,
                label: 'Estimates are off by',
                value: error == null ? 'No data' : Fmt.percent(error.abs()),
              ),
            ),
          ],
        ),
        const SectionHeader('Load per trip'),
        AppCard(
          child: BarChart(
            height: 160,
            format: (v) => v.toStringAsFixed(1),
            points: [
              for (final t in recent)
                ChartPoint(
                  Fmt.pattern('MMM', t.departs),
                  unit.fromGrams(t.itemGrams),
                ),
            ],
            highlight: recent.length - 1,
          ),
        ),
        const SectionHeader('Leave it at home'),
        if (insights.neverUsed.isEmpty)
          const Text('Nothing stands out. You use what you pack.'),
        for (final (name, usage, grams) in insights.neverUsed.take(5))
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(name),
            subtitle: Text(
              'Packed ${usage.packed == 1 ? 'once' : '${usage.packed} times'}, '
              'never used',
            ),
            trailing: Text(
              unit.small(grams),
              style: context.text.titleSmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
        const SectionHeader('Where the weight goes'),
        AppCard(
          child: Column(
            spacing: 14,
            children: [
              for (final MapEntry(key: c, value: grams) in byCategory.entries)
                Row(
                  children: [
                    Icon(c.icon, color: c.color, size: 20),
                    const SizedBox(width: 12),
                    SizedBox(width: 84, child: Text(c.label, maxLines: 1)),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: total == 0 ? 0 : grams / total,
                        minHeight: 8,
                        color: c.color,
                        backgroundColor: c.color.withValues(alpha: 0.13),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    SizedBox(
                      width: 44,
                      child: Text(
                        Fmt.percent(total == 0 ? 0 : grams / total),
                        textAlign: TextAlign.end,
                        style: context.text.labelLarge,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SectionHeader('History'),
        for (final trip in insights.finished.reversed)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: Icon(tripIcon(trip.type), color: context.colors.primary),
            title: Text(trip.name),
            subtitle: Text(Fmt.date(trip.departs)),
            trailing: Text(
              unit.large(trip.itemGrams),
              style: context.text.titleSmall,
            ),
            onTap: () => context.push<void>(TripPage(tripId: trip.id)),
          ),
      ],
    );
  }
}
