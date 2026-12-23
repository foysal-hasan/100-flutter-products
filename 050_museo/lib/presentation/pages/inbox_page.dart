import 'package:museo/core/core.dart';

import '../../domain/building.dart';
import '../../domain/inbox.dart';
import '../../domain/museum.dart';
import '../../domain/tour.dart';
import '../../domain/visit.dart';
import '../cubits/settings_cubit.dart';
import '../guide_context.dart';
import '../widgets/bits.dart';
import 'events_page.dart';
import 'exhibition_page.dart';
import 'passport_page.dart';
import 'ticket_page.dart';

List<InboxItem> _items(BuildContext context) => buildInbox(
  tickets: context.watch<CollectionCubit<Ticket>>().items,
  events: context.watch<CollectionCubit<MuseumEvent>>().items,
  shows: context.watch<CollectionCubit<Exhibition>>().items,
  works: context.watch<CollectionCubit<Artwork>>().items,
  albums: context.watch<CollectionCubit<Album>>().items,
  seen: context.watchSeen(),
  roomNames: {
    for (final r in context.watch<CollectionCubit<Room>>().items) r.id: r.name,
  },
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
      InboxKind.ticket => TicketPage(ticketId: item.targetId),
      InboxKind.event => EventPage(eventId: item.targetId),
      InboxKind.closing ||
      InboxKind.opening => ExhibitionPage(showId: item.targetId),
      InboxKind.passport => const PassportPage(),
    });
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
              title: 'Nothing new',
              message: 'Visits, events and closing shows appear here.',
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
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(14),
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 14,
      children: [
        IconBadge(switch (item.kind) {
          InboxKind.ticket => Icons.confirmation_number_outlined,
          InboxKind.event => Icons.event_rounded,
          InboxKind.closing => Icons.hourglass_bottom_rounded,
          InboxKind.opening => Icons.museum_outlined,
          InboxKind.passport => Icons.verified_outlined,
        }, color: context.colors.primary),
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
