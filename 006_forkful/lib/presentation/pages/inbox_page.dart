import 'package:forkful/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/clock.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/home_header.dart';
import 'offers_page.dart';
import 'order_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _open(BuildContext context, Activity item) {
    context.read<PreferencesCubit>().markRead([item.id]);
    context.push<void>(
      item.orderId == null ? const OffersPage() : OrderPage(id: item.orderId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = watchActivity(context).take(30).toList();
    final read = context.watch<PreferencesCubit>().state.readActivity;
    final hasUnread = items.any((a) => a.isUnread(read, Clock.now()));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead(
                    items.map((a) => a.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All quiet',
              message: 'Order updates and expiring offers land here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: items.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) => _ActivityTile(
                item: items[i],
                unread: items[i].isUnread(read, Clock.now()),
                onTap: () => _open(context, items[i]),
              ),
            ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.item,
    required this.unread,
    required this.onTap,
  });

  final Activity item;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = switch (item.kind) {
      ActivityKind.live => (
        Icons.delivery_dining_rounded,
        context.colors.primary,
      ),
      ActivityKind.delivered => (Icons.check_rounded, const Color(0xFF3C8D40)),
      ActivityKind.rate => (
        Icons.star_outline_rounded,
        const Color(0xFFC98200),
      ),
      ActivityKind.refund => (Icons.undo_rounded, const Color(0xFF3B73C4)),
      ActivityKind.voucher => (
        Icons.local_offer_outlined,
        context.colors.primary,
      ),
    };
    return ListTile(
      shape: const RoundedRectangleBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.14),
        child: Icon(icon, color: tone, size: 21),
      ),
      title: Text(
        item.title,
        style: context.text.titleSmall?.copyWith(
          fontWeight: unread ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      subtitle: Text(item.body),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        spacing: 6,
        children: [
          Text(
            agoLabel(item.at),
            style: context.text.labelSmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          CircleAvatar(
            radius: 4,
            backgroundColor: unread
                ? context.colors.primary
                : Colors.transparent,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
