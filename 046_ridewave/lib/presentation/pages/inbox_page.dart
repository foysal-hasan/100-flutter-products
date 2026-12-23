import 'package:ridewave/core/core.dart';

import '../../domain/inbox.dart';
import '../../domain/pricing.dart';
import '../../domain/reservation.dart';
import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../../domain/wallet.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import 'insights_page.dart';
import 'promos_page.dart';
import 'receipt_page.dart';
import 'reservation_page.dart';
import 'ticket_page.dart';
import 'add_card_page.dart';

List<InboxItem> _items(BuildContext context) => buildInbox(
  rides: context.watch<CollectionCubit<Ride>>().items,
  reservations: context.watch<CollectionCubit<Reservation>>().items,
  promos: context.watch<CollectionCubit<Promo>>().items,
  tickets: context.watch<CollectionCubit<Ticket>>().items,
  methods: context.watch<CollectionCubit<PaymentMethod>>().items,
  budgetCents: context.watch<SettingsCubit>().state.budgetCents,
  now: DateTime.now(),
);

int unreadCount(BuildContext context) {
  final read = context.watch<SettingsCubit>().state.readInbox;
  return _items(context).where((i) => !read.contains(i.id)).length;
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, InboxItem item) {
    context.read<SettingsCubit>().markRead([item.id]);
    context.push<void>(switch (item.kind) {
      InboxKind.upcoming => ReservationPage(id: item.targetId),
      InboxKind.rate => ReceiptPage(rideId: item.targetId),
      InboxKind.support => TicketPage(ticketId: item.targetId),
      InboxKind.promo => const PromosPage(),
      InboxKind.payment => const AddCardPage(),
      InboxKind.budget => const InsightsPage(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = _items(context);
    final read = context.watch<SettingsCubit>().state.readInbox;
    final hasUnread = items.any((i) => !read.contains(i.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (hasUnread)
            TextButton(
              onPressed: () => context.read<SettingsCubit>().markRead(
                items.map((i) => i.id),
              ),
              child: const Text('Mark all read'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message: 'Reminders, replies and promos appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _InboxCard(
                item: items[i],
                unread: !read.contains(items[i].id),
                onTap: () => _open(context, items[i]),
              ),
            ),
    );
  }
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
    required this.item,
    required this.unread,
    required this.onTap,
  });

  final InboxItem item;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (item.kind) {
      InboxKind.upcoming => (Icons.event_rounded, const Color(0xFF2563EB)),
      InboxKind.rate => (Icons.star_rounded, const Color(0xFFD97706)),
      InboxKind.promo => (Icons.sell_rounded, const Color(0xFF16A34A)),
      InboxKind.support => (
        Icons.support_agent_rounded,
        const Color(0xFF7C3AED),
      ),
      InboxKind.payment => (Icons.credit_card_rounded, const Color(0xFFDC2626)),
      InboxKind.budget => (Icons.savings_rounded, const Color(0xFFDC2626)),
    };
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(icon, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (unread)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 4),
              child: Icon(
                Icons.circle,
                size: 9,
                color: context.colors.tertiary,
              ),
            ),
        ],
      ),
    );
  }
}
