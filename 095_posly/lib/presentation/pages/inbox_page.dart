import 'package:posly/core/core.dart';

import '../../domain/item.dart';
import '../../domain/notice.dart';
import '../../domain/sale.dart';
import '../../domain/shift.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/blocks.dart';
import 'drawer_page.dart';
import 'items_page.dart';
import 'open_tickets_page.dart';

extension InboxContext on BuildContext {
  List<Notice> get inbox => notices(
    items: watch<CollectionCubit<Item>>().items,
    shifts: watch<CollectionCubit<Shift>>().items,
    sales: watch<CollectionCubit<Sale>>().items,
    openTickets: watch<CollectionCubit<OpenTicket>>().items,
    money: money,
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
    NoticeKind.soldOut => (
      Icons.remove_shopping_cart_outlined,
      const Color(0xFFDC2626),
    ),
    NoticeKind.lowStock => (
      Icons.inventory_2_outlined,
      const Color(0xFFD97706),
    ),
    NoticeKind.longShift => (
      Icons.lock_clock_outlined,
      const Color(0xFF7C3AED),
    ),
    NoticeKind.oldTicket => (
      Icons.table_restaurant_outlined,
      const Color(0xFF2563EB),
    ),
    NoticeKind.variance => (Icons.savings_outlined, const Color(0xFFDC2626)),
  };

  void _open(BuildContext context, Notice n) {
    context.read<PreferencesCubit>().markRead([n.id]);
    switch (n.kind) {
      case NoticeKind.soldOut || NoticeKind.lowStock:
        final item = context.read<CollectionCubit<Item>>().byId(n.targetId);
        if (item != null) context.sheet<void>((_) => RestockSheet(item));
      case NoticeKind.longShift:
        context.push<void>(const DrawerPage());
      case NoticeKind.oldTicket:
        context.push<void>(const OpenTicketsPage());
      case NoticeKind.variance:
        context.push<void>(ShiftPage(shiftId: n.targetId));
    }
  }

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
              message: 'Low stock, old tickets and drawer differences.',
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
                        titleLines: 2,
                        subtitle: n.detail,
                        trailing: read.contains(n.id)
                            ? null
                            : CircleAvatar(
                                radius: 4,
                                backgroundColor: context.colors.primary,
                              ),
                        onTap: () => _open(context, n),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}
