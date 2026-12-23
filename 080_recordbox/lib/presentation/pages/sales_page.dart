import 'package:recordbox/core/core.dart';

import '../../domain/crate.dart';
import '../cubits/crate_actions.dart';
import '../widgets/cover_art.dart';

class SalesPage extends StatelessWidget {
  const SalesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sales')),
    body: CollectionView<Sale>(
      empty: const EmptyState(
        icon: Icons.sell_outlined,
        title: 'Nothing sold yet',
        message: 'Open a record and choose "Record a sale" from the menu.',
      ),
      builder: (context, sales) {
        final sorted = [...sales]..sort((a, b) => b.soldAt.compareTo(a.soldAt));
        final profit = sales.fold<int>(0, (sum, s) => sum + s.profitCents);
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.money(profit.abs()),
                    style: context.text.displaySmall?.copyWith(
                      color: profit >= 0
                          ? context.positive
                          : context.colors.error,
                    ),
                  ),
                  Text(
                    '${profit >= 0 ? 'profit' : 'loss'} on ${sales.length} '
                    'sales, after fees',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final sale in sorted) _SaleRow(sale: sale),
          ],
        );
      },
    ),
  );
}

class _SaleRow extends StatelessWidget {
  const _SaleRow({required this.sale});

  final Sale sale;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        SizedBox.square(
          dimension: 64,
          child: CoverArt(
            title: sale.title,
            artist: sale.artist,
            color: sale.color,
            year: sale.year,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                sale.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleMedium,
              ),
              Text(
                [
                  Fmt.date(sale.soldAt),
                  if (sale.buyer.isNotEmpty) sale.buyer,
                ].join(', '),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              context.money(sale.soldCents),
              style: context.text.titleMedium,
            ),
            Text(
              '${sale.profitCents >= 0 ? '+' : '-'}'
              '${context.money(sale.profitCents.abs())}',
              style: context.text.labelMedium?.copyWith(
                color: sale.profitCents >= 0
                    ? context.positive
                    : context.colors.error,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
