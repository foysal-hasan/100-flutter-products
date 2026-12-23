import 'package:flutter/services.dart';
import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/record_tile.dart';
import 'sales_page.dart';

/// Value, growth, genres and listening habits.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  Future<void> _export(BuildContext context, Crate crate) async {
    await Clipboard.setData(ClipboardData(text: crate.csv));
    if (context.mounted) {
      context.toast('Inventory of ${crate.records.length} copied as CSV');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Insights'),
      actions: [
        IconButton(
          tooltip: 'Copy inventory as CSV',
          onPressed: () => _export(
            context,
            Crate(records: context.read<CollectionCubit<VinylRecord>>().items),
          ),
          icon: const Icon(Icons.ios_share_rounded),
        ),
      ],
    ),
    body: CollectionView<VinylRecord>(
      empty: const EmptyState(
        icon: Icons.insights_rounded,
        title: 'Nothing to count yet',
        message: 'Add records to see their value and your habits.',
      ),
      builder: (context, records) {
        final crate = context.watchCrate();
        final now = DateTime.now();
        final month = DateTime(now.year, now.month, now.day - 30);
        final recent = crate.spins.where((s) => !s.at.isBefore(month));
        final hours = recent.fold<int>(0, (sum, s) => sum + s.seconds) / 3600;
        final top = crate.topSpins(month);
        final best = [...records]
          ..sort((a, b) => b.valueCents.compareTo(a.valueCents));
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            _Growth(crate: crate),
            const SizedBox(height: 14),
            Row(
              spacing: 12,
              children: [
                Expanded(
                  child: StatTile(
                    label: 'spins in 30 days',
                    value: '${recent.length}',
                  ),
                ),
                Expanded(
                  child: StatTile(
                    label: 'hours listened',
                    value: hours.toStringAsFixed(1),
                  ),
                ),
              ],
            ),
            const SectionHeader('Value by genre'),
            _Genres(crate: crate),
            if (top.isNotEmpty) ...[
              const SectionHeader('On repeat this month'),
              for (final entry in top.take(3))
                RecordTile(
                  record: entry.record,
                  trailing: Text(
                    entry.count == 1 ? '1 spin' : '${entry.count} spins',
                    style: context.text.titleSmall,
                  ),
                ),
            ],
            const SectionHeader('Most valuable'),
            for (final record in best.take(3))
              RecordTile(
                record: record,
                trailing: Text(
                  context.money(record.valueCents),
                  style: context.text.titleSmall,
                ),
              ),
            const SizedBox(height: 12),
            AppCard(
              onTap: () => context.push<void>(const SalesPage()),
              child: Row(
                children: [
                  const Icon(Icons.sell_outlined),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${crate.sales.length} records sold',
                      style: context.text.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

class _Growth extends StatelessWidget {
  const _Growth({required this.crate});

  final Crate crate;

  @override
  Widget build(BuildContext context) {
    final growth = crate.growth(12, DateTime.now());
    final gain = crate.valueCents - crate.paidCents;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.money(crate.valueCents),
            style: context.text.displaySmall,
          ),
          Text(
            '${crate.records.length} records, '
            '${gain >= 0 ? 'up' : 'down'} ${context.money(gain.abs())} on what '
            'you paid',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          LineChart(
            height: 120,
            values: [for (final g in growth) g.cents / 100],
            labels: [
              for (final (i, g) in growth.indexed)
                if (i % 3 == 0 || i == growth.length - 1)
                  Fmt.pattern('MMM', g.month),
            ],
          ),
        ],
      ),
    );
  }
}

class _Genres extends StatelessWidget {
  const _Genres({required this.crate});

  final Crate crate;

  @override
  Widget build(BuildContext context) {
    final genres = crate.valueByGenre;
    final top = genres.first.value;
    return Column(
      spacing: 10,
      children: [
        for (final genre in genres.take(7))
          Row(
            children: [
              SizedBox(width: 88, child: Text(genre.key)),
              Expanded(
                child: LinearProgressIndicator(
                  value: top == 0 ? 0 : genre.value / top,
                  minHeight: 14,
                  borderRadius: BorderRadius.circular(4),
                  backgroundColor: Colors.transparent,
                ),
              ),
              SizedBox(
                width: 64,
                child: Text(
                  context.money(genre.value, short: true),
                  textAlign: TextAlign.end,
                  style: context.text.labelLarge,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
