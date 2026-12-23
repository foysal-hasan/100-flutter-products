import 'package:pipeline_crm/core/core.dart';

import '../../domain/activity.dart';
import '../../domain/deal.dart';
import '../../domain/notice.dart';
import '../../domain/quote.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/deal_card.dart';
import 'deal_detail_page.dart';
import 'quote_page.dart';

extension InboxContext on BuildContext {
  List<Notice> get inbox {
    final preferences = watch<PreferencesCubit>().state;
    return notices(
          deals: watch<CollectionCubit<Deal>>().items,
          activities: watch<CollectionCubit<Activity>>().items,
          quotes: watch<CollectionCubit<Quote>>().items,
          access: preferences.access,
          now: DateTime.now(),
        )
        .where((n) => preferences.idleAlerts || n.kind != NoticeKind.idle)
        .toList();
  }
}

class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.watch<PreferencesCubit>().state.readNotices;
    final unread = context.inbox.where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Inbox',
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
    NoticeKind.overdue => (Icons.alarm_rounded, const Color(0xFFDC2626)),
    NoticeKind.closeDate => (Icons.event_busy_rounded, const Color(0xFFDC2626)),
    NoticeKind.approval => (Icons.gavel_rounded, const Color(0xFF7C3AED)),
    NoticeKind.expiring => (
      Icons.request_quote_outlined,
      const Color(0xFF0284C7),
    ),
    NoticeKind.idle => (
      Icons.hourglass_bottom_rounded,
      const Color(0xFFD97706),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<PreferencesCubit>();
    final read = cubit.state.readNotices;
    final items = context.inbox;
    final hasUnread = items.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => cubit.markRead(items.map((n) => n.id))
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'All caught up',
              message: 'Overdue work, approvals and quiet deals appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                RowGroup(
                  children: [
                    for (final n in items)
                      _NoticeTile(
                        notice: n,
                        style: _style(n.kind),
                        isRead: read.contains(n.id),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({
    required this.notice,
    required this.style,
    required this.isRead,
  });

  final Notice notice;
  final (IconData, Color) style;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = style;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      onTap: () {
        context.read<PreferencesCubit>().markRead([notice.id]);
        final quoteId = notice.quoteId;
        context.push<void>(
          quoteId == null
              ? DealDetailPage(dealId: notice.dealId)
              : QuotePage(quoteId: quoteId),
        );
      },
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        notice.title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.titleSmall?.copyWith(
          fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
        ),
      ),
      subtitle: Text(
        notice.kind == NoticeKind.expiring
            ? notice.detail
            : '${notice.detail} · ${Fmt.dayMonth(notice.at)}',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: context.text.bodySmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      trailing: isRead
          ? null
          : Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: context.colors.primary,
                shape: BoxShape.circle,
              ),
            ),
    );
  }
}
