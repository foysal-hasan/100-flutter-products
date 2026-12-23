import 'package:stockroom/core/core.dart';

import '../../domain/notice.dart';
import '../../domain/product.dart';
import '../../domain/purchase_order.dart';
import '../../domain/stock_count.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'count_page.dart';
import 'order_page.dart';
import 'product_page.dart';

extension InboxContext on BuildContext {
  List<Notice> get inbox => notices(
    products: watch<CollectionCubit<Product>>().items,
    orders: watch<CollectionCubit<PurchaseOrder>>().items,
    counts: watch<CollectionCubit<StockCount>>().items,
    role: role,
    now: DateTime.now(),
  );
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context.inbox.where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Alerts',
      onPressed: () => context.push<void>(const InboxPage()),
      icon: Badge.count(
        count: unread,
        isLabelVisible: unread > 0,
        child: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  static (IconData, Color) _style(NoticeKind kind) => switch (kind) {
    NoticeKind.outOfStock => (
      Icons.production_quantity_limits_rounded,
      const Color(0xFFDC2626),
    ),
    NoticeKind.lowStock => (
      Icons.trending_down_rounded,
      const Color(0xFFEA580C),
    ),
    NoticeKind.lateOrder => (Icons.schedule_rounded, const Color(0xFFDC2626)),
    NoticeKind.countReview => (
      Icons.fact_check_outlined,
      const Color(0xFF2563EB),
    ),
  };

  Widget _page(Notice n) => switch (n.kind) {
    NoticeKind.lateOrder => OrderPage(orderId: n.targetId),
    NoticeKind.countReview => CountPage(countId: n.targetId),
    _ => ProductPage(productId: n.targetId),
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final read = cubit.state.readNotices;
    final items = context.inbox;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerts'),
        actions: [
          TextButton(
            onPressed: items.any((n) => !read.contains(n.id))
                ? () => cubit.markRead(items.map((n) => n.id))
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All good',
              message: 'Low stock, late orders and counts appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
              children: [
                RowGroup(
                  children: [
                    for (final n in items)
                      InfoTile(
                        leading: IconTile(
                          _style(n.kind).$1,
                          color: _style(n.kind).$2,
                        ),
                        title: n.title,
                        subtitle: n.detail,
                        trailing: read.contains(n.id)
                            ? null
                            : CircleAvatar(
                                radius: 4,
                                backgroundColor: context.colors.primary,
                              ),
                        onTap: () {
                          cubit.markRead([n.id]);
                          context.push<void>(_page(n));
                        },
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
