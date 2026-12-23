import 'package:parcelo/core/core.dart';

import '../../domain/carrier.dart';
import '../../domain/shipment.dart';
import '../../domain/stats.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import 'carrier_page.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Delivery stats')),
    body: CollectionView<Shipment>(
      builder: (context, all) {
        final stats = DeliveryStats(all);
        if (stats.delivered.isEmpty) {
          return const EmptyState(
            icon: Icons.insights_rounded,
            title: 'No deliveries yet',
            message: 'Numbers appear after your first parcel arrives.',
          );
        }
        final months = monthlyDeliveries(all, DateTime.now());
        final sent = all.where((s) => s.isOutgoing);
        final postage = sent.fold(0, (sum, s) => sum + s.shippingCents);
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  ProgressRing(
                    value: stats.onTimeRate,
                    size: 116,
                    thickness: 13,
                    color: context.colors.tertiary,
                    child: Text(
                      Fmt.percent(stats.onTimeRate),
                      style: context.text.headlineSmall,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${stats.onTime} of ${stats.delivered.length} on time',
                          style: context.text.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${stats.averageDays.toStringAsFixed(1)} days from '
                          'label to door on average.',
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
            const SectionHeader('Who keeps their word'),
            Card(
              child: Column(
                children: [
                  for (final (i, (carrier, record)) in carrierRanking(
                    all,
                  ).indexed) ...[
                    if (i > 0) const Divider(indent: 66),
                    _CarrierRow(carrier: carrier, stats: record),
                  ],
                ],
              ),
            ),
            const SectionHeader('Arrivals by month'),
            AppCard(
              child: BarChart(
                height: 132,
                highlight: months.length - 1,
                format: (v) => v == 0 ? '' : v.toStringAsFixed(0),
                points: [
                  for (final (month, count) in months)
                    ChartPoint(Fmt.pattern('MMM', month), count.toDouble()),
                ],
              ),
            ),
            const SectionHeader('Sending'),
            FactCard(
              children: [
                FactRow('Parcels sent', '${sent.length}'),
                FactRow('Postage paid', context.prefs.money(postage)),
                if (sent.isNotEmpty)
                  FactRow(
                    'Average label',
                    context.prefs.money((postage / sent.length).round()),
                  ),
              ],
            ),
          ],
        );
      },
    ),
  );
}

class _CarrierRow extends StatelessWidget {
  const _CarrierRow({required this.carrier, required this.stats});

  final Carrier carrier;
  final DeliveryStats stats;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(CarrierPage(carrier: carrier)),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CarrierMark(carrier),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        carrier.label,
                        style: context.text.titleSmall,
                      ),
                    ),
                    Text(
                      '${Fmt.percent(stats.onTimeRate)} on time',
                      style: context.text.titleSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                LinearProgressIndicator(
                  value: stats.onTimeRate,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  color: Color(carrier.colorValue),
                  backgroundColor: context.colors.outlineVariant,
                ),
                const SizedBox(height: 6),
                Text(
                  '${stats.delivered.length} delivered, '
                  '${stats.averageDays.toStringAsFixed(1)} days on average',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
