import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/inbox.dart';
import '../../domain/packing.dart';
import '../../domain/site.dart';
import '../cubits/settings_cubit.dart';
import '../widgets/bits.dart';
import 'booking_page.dart';
import 'packing_page.dart';

List<InboxItem> _items(BuildContext context) => buildInbox(
  bookings: context.watch<CollectionCubit<Booking>>().items,
  sites: context.watch<CollectionCubit<Campsite>>().items,
  gear: context.watch<CollectionCubit<GearItem>>().items,
  reviews: context.watch<CollectionCubit<SiteReview>>().items,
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
    final booking = context.read<CollectionCubit<Booking>>().byId(
      item.bookingId,
    );
    if (booking == null) return;
    context.push<void>(
      item.kind == InboxKind.packing
          ? PackingPage(booking: booking)
          : BookingPage(bookingId: booking.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _items(context);
    final read = context.watch<SettingsCubit>().state.readInbox;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (items.any((i) => !read.contains(i.id)))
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
              title: 'All quiet at camp',
              message: 'Gate codes, reminders and refunds appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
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
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        IconBadge(
          switch (item.kind) {
            InboxKind.arrival => Icons.key_rounded,
            InboxKind.packing => Icons.backpack_rounded,
            InboxKind.deadline => Icons.timer_outlined,
            InboxKind.review => Icons.rate_review_outlined,
            InboxKind.refund => Icons.undo_rounded,
          },
          color: item.kind == InboxKind.arrival
              ? context.colors.tertiary
              : context.colors.primary,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: context.text.titleSmall),
              const SizedBox(height: 3),
              Text(
                item.body,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (unread) Icon(Icons.circle, size: 9, color: context.colors.primary),
      ],
    ),
  );
}
