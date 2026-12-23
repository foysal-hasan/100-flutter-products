import 'package:tickerly/core/core.dart';

import '../../domain/order.dart';
import '../cubits/trading_cubit.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import '../widgets/note_sheet.dart';
import 'stock_page.dart';

/// Status, figures and reasoning of one order.
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, required this.orderId, this.isNew = false});

  final String orderId;

  /// Shows the confirmation header right after placing it.
  final bool isNew;

  Future<void> _cancel(BuildContext context, Order order) async {
    final cubit = context.read<TradingCubit>();
    final done = await cubit.cancel(order);
    if (done && context.mounted) context.toast('Order cancelled');
  }

  Future<void> _editNote(BuildContext context, Order order) async {
    final cubit = context.read<CollectionCubit<Order>>();
    final note = await context.sheet<String>(
      (_) => NoteSheet(initial: order.note),
    );
    if (note != null) await cubit.update(order.withNote(note));
  }

  @override
  Widget build(BuildContext context) {
    final order = context
        .watchOrders()
        .where((o) => o.id == orderId)
        .firstOrNull;
    if (order == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.list_alt_rounded,
          title: 'Order not found',
        ),
      );
    }
    final stock = context.watchMarket()[order.symbol];
    final trade = context
        .watchPortfolio()
        .trades
        .where((t) => t.order.id == order.id)
        .firstOrNull;
    final since = order.isFilled && order.isBuy && stock != null
        ? stock.price / order.price! - 1
        : null;
    final tone = switch (order.status) {
      OrderStatus.filled => context.colors.primary,
      OrderStatus.open => const Color(0xFFE5A83B),
      _ => context.colors.onSurfaceVariant,
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Order')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 34,
              backgroundColor: tone.withValues(alpha: 0.16),
              child: Icon(
                switch (order.status) {
                  OrderStatus.filled => Icons.check_rounded,
                  OrderStatus.open => Icons.hourglass_top_rounded,
                  _ => Icons.block_rounded,
                },
                size: 34,
                color: tone,
              ),
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(
            switch (order.status) {
              OrderStatus.filled =>
                '${order.isBuy ? 'Bought' : 'Sold'} ${order.shares} '
                    '${order.symbol}',
              _ => '${order.side.label} ${order.shares} ${order.symbol}',
            },
            textAlign: TextAlign.center,
            style: context.text.headlineSmall,
          ),
          Text(
            order.isOpen
                ? 'Waiting for ${Fmt.money(order.triggerPrice ?? 0)}'
                : isNew
                ? '${Fmt.money(order.total)} at ${Fmt.money(order.price ?? 0)}'
                : '${order.status.label} ${Fmt.date(order.closedAt ?? order.placedAt)}',
            textAlign: TextAlign.center,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.xl),
          DataRowTile('Status', order.status.label, color: tone),
          DataRowTile('Type', order.type.label),
          if (order.triggerPrice != null)
            DataRowTile(
              '${order.type.label} price',
              Fmt.money(order.triggerPrice!),
            ),
          if (order.price != null) ...[
            DataRowTile('Filled at', Fmt.money(order.price!)),
            DataRowTile('Total', Fmt.money(order.total)),
          ],
          if (order.isOpen && stock != null)
            DataRowTile(
              'Distance',
              signedPercent(order.triggerPrice! / stock.price - 1),
            ),
          if (since != null)
            DataRowTile(
              'Price since then',
              signedPercent(since),
              color: changeColor(context, since),
            ),
          if (trade != null) ...[
            DataRowTile(
              'Result',
              '${signedMoney(trade.profit)} (${signedPercent(trade.returnRate)})',
              color: changeColor(context, trade.profit),
            ),
            DataRowTile('Held for', '${trade.daysHeld} days'),
          ],
          DataRowTile(
            'Placed',
            '${Fmt.date(order.placedAt)}, ${Fmt.time(order.placedAt)}',
          ),
          DataRowTile(
            'Stock',
            stock?.name ?? order.symbol,
            onTap: () => context.push<void>(StockPage(symbol: order.symbol)),
          ),
          const SectionHeader('Your reasoning'),
          AppCard(
            onTap: () => _editNote(context, order),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    order.note.isEmpty
                        ? 'Write down why. You will learn more from it later.'
                        : order.note,
                    style: context.text.bodyMedium?.copyWith(
                      color: order.note.isEmpty
                          ? context.colors.onSurfaceVariant
                          : null,
                    ),
                  ),
                ),
                const SizedBox(width: Gap.md),
                const Icon(Icons.edit_outlined, size: 20),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          if (order.isOpen)
            OutlinedButton(
              onPressed: () => _cancel(context, order),
              child: const Text('Cancel order'),
            ),
          if (isNew)
            Padding(
              padding: const EdgeInsets.only(top: Gap.sm),
              child: FilledButton(
                onPressed: () => context.pop<void>(),
                child: const Text('Done'),
              ),
            ),
        ],
      ),
    );
  }
}
