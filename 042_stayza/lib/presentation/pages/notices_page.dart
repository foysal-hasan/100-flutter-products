import 'package:stayza/core/core.dart';

import '../../domain/notices.dart';
import '../cubits/preferences_cubit.dart';
import '../stay_context.dart';
import 'chat_page.dart';
import 'trip_page.dart';

class NoticesPage extends StatelessWidget {
  const NoticesPage({super.key});

  void _open(BuildContext context, Notice notice) {
    context.read<PreferencesCubit>().markRead([notice.id]);
    if (notice.bookingId != null) {
      context.push<void>(TripPage(bookingId: notice.bookingId!));
      return;
    }
    final chat = context
        .read<ConversationCubit>()
        .items
        .where((c) => c.listingId == notice.listingId)
        .firstOrNull;
    if (chat != null) context.push<void>(ChatPage(conversationId: chat.id));
  }

  @override
  Widget build(BuildContext context) {
    final notices = context.watchNotices();
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PreferencesCubit>().markRead([
                    for (final n in notices) n.id,
                  ])
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'You are up to date',
              message: 'Door codes, balances and refund deadlines appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) => _NoticeCard(
                notice: notices[i],
                isRead: read.contains(notices[i].id),
                onTap: () => _open(context, notices[i]),
              ),
            ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  const _NoticeCard({
    required this.notice,
    required this.isRead,
    required this.onTap,
  });

  final Notice notice;
  final bool isRead;
  final VoidCallback onTap;

  IconData get _icon => switch (notice.kind) {
    NoticeKind.arrival => Icons.luggage_rounded,
    NoticeKind.access => Icons.key_rounded,
    NoticeKind.balance => Icons.credit_card_rounded,
    NoticeKind.refund => Icons.event_busy_rounded,
    NoticeKind.review => Icons.star_rounded,
    NoticeKind.message => Icons.chat_bubble_rounded,
  };

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.all(14),
    child: Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: context.colors.primary.withValues(
            alpha: isRead ? 0.06 : 0.14,
          ),
          child: Icon(_icon, size: 22, color: context.colors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                notice.title,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
                ),
              ),
              Text(
                notice.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (!isRead)
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: CircleAvatar(
              radius: 4,
              backgroundColor: context.colors.primary,
            ),
          ),
      ],
    ),
  );
}
