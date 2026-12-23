import 'package:tickerly/core/core.dart';

import '../../domain/activity.dart';
import '../cubits/preferences_cubit.dart';
import '../market_context.dart';
import '../widgets/change_text.dart';
import 'order_page.dart';
import 'stock_page.dart';

List<Activity> _watchActivity(BuildContext context) => buildActivity(
  orders: context.watchOrders(),
  alerts: context.watchAlerts(),
  portfolio: context.watchPortfolio(),
);

/// App-bar bell counting what happened since the feed was last opened.
class ActivityButton extends StatelessWidget {
  const ActivityButton({super.key});

  @override
  Widget build(BuildContext context) {
    final seen = context.watch<ActivitySeenCubit>().state;
    final unread = _watchActivity(
      context,
    ).where((a) => a.date.isAfter(seen)).length;
    return IconButton(
      tooltip: 'Activity',
      onPressed: () => context.push<void>(const ActivityPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

/// Fills, alerts and dividends in order of time.
class ActivityPage extends StatefulWidget {
  const ActivityPage({super.key});

  @override
  State<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends State<ActivityPage> {
  late final DateTime _seenBefore = context.read<ActivitySeenCubit>().state;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ActivitySeenCubit>().markSeen();
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _watchActivity(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Nothing happened yet',
              message: 'Trades, price alerts and dividends appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: items.length,
              itemBuilder: (context, i) {
                final item = items[i];
                final startsMonth =
                    i == 0 ||
                    items[i - 1].date.month != item.date.month ||
                    items[i - 1].date.year != item.date.year;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (startsMonth)
                      SectionHeader(
                        Fmt.pattern('MMMM y', item.date),
                        padding: const EdgeInsets.only(top: 16, bottom: 4),
                      ),
                    _ActivityTile(item, isNew: item.date.isAfter(_seenBefore)),
                  ],
                );
              },
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile(this.item, {required this.isNew});

  final Activity item;
  final bool isNew;

  @override
  Widget build(BuildContext context) {
    final (icon, title, detail) = switch (item.kind) {
      ActivityKind.bought => (
        Icons.add_rounded,
        'Bought ${item.shares} ${item.symbol}',
        '-${Fmt.money(item.amount)}',
      ),
      ActivityKind.sold => (
        Icons.remove_rounded,
        'Sold ${item.shares} ${item.symbol}',
        '+${Fmt.money(item.amount)}',
      ),
      ActivityKind.orderClosed => (
        Icons.block_rounded,
        'Order for ${item.symbol} ended',
        'Not filled',
      ),
      ActivityKind.alert => (
        Icons.notifications_active_outlined,
        '${item.symbol} reached your price',
        Fmt.money(item.amount),
      ),
      ActivityKind.dividend => (
        Icons.savings_outlined,
        'Dividend from ${item.symbol}',
        '+${Fmt.money(item.amount)}',
      ),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: context.colors.primary.withValues(alpha: 0.14),
        child: Icon(icon, size: 20, color: context.colors.primary),
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Caption(Fmt.weekday(item.date)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          Text(detail, style: context.text.titleSmall),
          if (isNew)
            CircleAvatar(radius: 4, backgroundColor: context.colors.primary),
        ],
      ),
      onTap: () => context.push<void>(
        item.orderId == null
            ? StockPage(symbol: item.symbol)
            : OrderPage(orderId: item.orderId!),
      ),
    );
  }
}
