import 'package:tickerly/core/core.dart';

import '../../domain/order.dart';
import '../../domain/watchlist.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import 'alert_sheet.dart';
import 'order_page.dart';
import 'stock_page.dart';

enum _Section {
  open('Open'),
  history('History'),
  alerts('Alerts');

  const _Section(this.label);

  final String label;
}

/// Open orders, order history and price alerts, optionally for one stock.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, this.symbol});

  final String? symbol;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late _Section _section = widget.symbol == null
      ? _Section.open
      : _Section.history;

  bool _matches(String symbol) =>
      widget.symbol == null || widget.symbol == symbol;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.symbol == null ? 'Orders' : '${widget.symbol} orders'),
    ),
    body: CollectionView<Order>(
      builder: (context, all) {
        final orders = all.where((o) => _matches(o.symbol)).toList()
          ..sort((a, b) => b.placedAt.compareTo(a.placedAt));
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<_Section>(
                  showSelectedIcon: false,
                  segments: [
                    for (final s in _Section.values)
                      ButtonSegment(value: s, label: Text(s.label)),
                  ],
                  selected: {_section},
                  onSelectionChanged: (v) => setState(() => _section = v.first),
                ),
              ),
            ),
            Expanded(
              child: switch (_section) {
                _Section.open => _OrderList(
                  orders.where((o) => o.isOpen).toList(),
                  emptyTitle: 'No open orders',
                  emptyMessage:
                      'Limit and stop orders wait here until the price is '
                      'right.',
                ),
                _Section.history => _OrderList(
                  orders.where((o) => !o.isOpen).toList(),
                  emptyTitle: 'No orders yet',
                  emptyMessage: 'Your first trade shows up here.',
                ),
                _Section.alerts => _Alerts(
                  context
                      .watchAlerts()
                      .where((a) => _matches(a.symbol))
                      .toList(),
                ),
              },
            ),
          ],
        );
      },
    ),
  );
}

class _OrderList extends StatelessWidget {
  const _OrderList(
    this.orders, {
    required this.emptyTitle,
    required this.emptyMessage,
  });

  final List<Order> orders;
  final String emptyTitle;
  final String emptyMessage;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return EmptyState(
        icon: Icons.list_alt_rounded,
        title: emptyTitle,
        message: emptyMessage,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const Divider(indent: 52),
      itemBuilder: (context, i) => OrderTile(orders[i]),
    );
  }
}

class OrderTile extends StatelessWidget {
  const OrderTile(this.order, {super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final price = context.watchMarket()[order.symbol]?.price;
    return InkWell(
      onTap: () => context.push<void>(OrderPage(orderId: order.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            TickerBadge(order.symbol),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${order.side.label} ${order.shares} ${order.symbol}',
                    style: context.text.titleSmall,
                  ),
                  Caption(
                    order.isOpen
                        ? '${order.type.label} at '
                              '${Fmt.money(order.triggerPrice ?? 0)}'
                        : '${order.isFilled ? order.type.label : order.status.label}'
                              ' · ${Fmt.date(order.closedAt ?? order.placedAt)}',
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Fmt.money(order.total),
                  style: context.text.titleSmall?.copyWith(
                    color: order.isFilled || order.isOpen
                        ? null
                        : context.colors.onSurfaceVariant,
                  ),
                ),
                if (order.isOpen && price != null)
                  Caption(
                    '${Fmt.percent((order.triggerPrice! / price - 1).abs(), decimals: 1)}'
                    ' away',
                  )
                else if (order.price != null)
                  Caption('at ${Fmt.money(order.price!)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Alerts extends StatelessWidget {
  const _Alerts(this.alerts);

  final List<PriceAlert> alerts;

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return EmptyState(
        icon: Icons.notifications_none_rounded,
        title: 'No price alerts',
        message: 'Open a stock and tap the bell to set one.',
        actionLabel: 'Browse stocks',
        onAction: () => AppShell.goTo(context, 1),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        for (final (title, items) in [
          ('Waiting', alerts.where((a) => a.isActive)),
          ('Reached', alerts.where((a) => !a.isActive)),
        ])
          if (items.isNotEmpty) ...[
            SectionHeader(
              title,
              padding: const EdgeInsets.only(top: 16, bottom: 4),
            ),
            for (final a in items)
              AlertTile(
                a,
                onTap: () => context.push<void>(StockPage(symbol: a.symbol)),
              ),
          ],
      ],
    );
  }
}
