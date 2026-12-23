import 'package:currencygo/core/core.dart';

import '../../domain/currency.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/bits.dart';
import '../widgets/cash_sheet.dart';

/// Cash on hand and what it really cost.
class CashPage extends StatelessWidget {
  const CashPage({super.key, required this.trip});

  final Trip trip;

  void _remove(BuildContext context, CashTopUp item, CashPocket? pocket) {
    if (pocket != null && pocket.left < item.amount) {
      return context.toast('Some of this cash is already spent');
    }
    final cubit = context.read<CollectionCubit<CashTopUp>>()..remove(item.id);
    showUndo(context, 'Cash record removed', () => cubit.add(item));
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watchHome();
    final spends = context.watch<CollectionCubit<Spend>>().items.where(
      (s) => s.tripId == trip.id,
    );
    final topUps =
        context
            .watch<CollectionCubit<CashTopUp>>()
            .items
            .where((c) => c.tripId == trip.id)
            .toList()
          ..sort((a, b) => b.date.compareTo(a.date));
    final pockets = CashPocket.of(topUps, spends);
    return Scaffold(
      appBar: AppBar(title: const Text('Cash on hand')),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_cash',
        backgroundColor: context.colors.primary,
        foregroundColor: context.colors.onPrimary,
        onPressed: () => context.sheet<void>((_) => CashSheet(trip: trip)),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add cash'),
      ),
      body: topUps.isEmpty
          ? const EmptyState(
              icon: Icons.payments_outlined,
              title: 'No cash recorded',
              message:
                  'Add withdrawals to see what is left and what the '
                  'exchange really cost.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
              children: [
                for (final p in pockets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _PocketCard(pocket: p, home: home),
                  ),
                const SectionHeader('Where it came from'),
                for (final c in topUps)
                  RowTile(
                    leading: IconBadge(
                      Icons.south_west_rounded,
                      color: context.colors.primary,
                    ),
                    title: c.source,
                    subtitle:
                        '${Fmt.dayMonth(c.date)}, cost ${home.ofUsd(c.usd)}',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          context.currency(c.code)?.format(c.amount) ?? '',
                          style: context.text.titleMedium,
                        ),
                        IconButton(
                          tooltip: 'Remove record',
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _remove(
                            context,
                            c,
                            pockets.where((p) => p.code == c.code).firstOrNull,
                          ),
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PocketCard extends StatelessWidget {
  const _PocketCard({required this.pocket, required this.home});

  final CashPocket pocket;
  final Currency home;

  @override
  Widget build(BuildContext context) {
    final currency = context.currency(pocket.code);
    if (currency == null) return const SizedBox.shrink();
    final cost = pocket.effectiveRate == 0
        ? 0.0
        : currency.rate / pocket.effectiveRate - 1;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(currency.format(pocket.left), style: context.text.displaySmall),
          Text(
            'about ${home.ofUsd(pocket.left / currency.rate)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: pocket.received == 0
                ? 0
                : (pocket.left / pocket.received).clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: context.colors.outlineVariant,
          ),
          const SizedBox(height: 10),
          InfoRow('Received', currency.format(pocket.received)),
          InfoRow('Paid in cash', currency.format(pocket.spent)),
          InfoRow(
            'Your real rate',
            '${formatRate(pocket.effectiveRate)} per USD',
          ),
          InfoRow(
            'Cost of exchanging',
            Fmt.percent(cost < 0 ? 0 : cost, decimals: 1),
            color: cost > 0.03 ? context.colors.error : null,
          ),
        ],
      ),
    );
  }
}
