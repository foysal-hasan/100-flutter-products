import 'package:scanvault/core/core.dart';

import '../../domain/document.dart';
import '../../domain/notice.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import 'bin_page.dart';
import 'document_page.dart';

List<Notice> _noticesOf(BuildContext context) {
  final prefs = context.prefs;
  return buildNotices(
    documents: context.watch<CollectionCubit<ScanDocument>>().items,
    now: DateTime.now(),
    warnDays: prefs.warnDays,
    retentionDays: prefs.retentionDays,
  );
}

/// App-bar bell with the number of unread reminders.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final unread = _noticesOf(
      context,
    ).where((n) => !read.contains(n.id)).length;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        tooltip: 'Reminders',
        onPressed: () => context.push<void>(const InboxPage()),
        icon: Badge.count(
          count: unread,
          isLabelVisible: unread > 0,
          child: const Icon(Icons.notifications_none_rounded),
        ),
      ),
    );
  }
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final notices = _noticesOf(context);
    final hasUnread = notices.any((n) => !read.contains(n.id));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminders'),
        actions: [
          TextButton(
            onPressed: hasUnread
                ? () => context.read<PrefsCubit>().markRead(
                    notices.map((n) => n.id),
                  )
                : null,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.event_available_outlined,
              title: 'No dates coming up',
              message: 'Documents with an expiry date are watched for you.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 72),
              itemBuilder: (context, i) => _NoticeTile(
                notice: notices[i],
                isUnread: !read.contains(notices[i].id),
              ),
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.isUnread});

  final Notice notice;
  final bool isUnread;

  void _open(BuildContext context) {
    context.read<PrefsCubit>().markRead([notice.id]);
    context.push<void>(
      notice.kind == NoticeKind.bin
          ? const BinPage()
          : DocumentPage(documentId: notice.document.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tone = switch (notice.kind) {
      NoticeKind.expired => context.colors.error,
      NoticeKind.expiring => readable(context, warnColor),
      NoticeKind.bin => context.colors.onSurfaceVariant,
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.13),
        child: Icon(
          notice.kind == NoticeKind.bin
              ? Icons.delete_outline_rounded
              : kindIcon(notice.document.kind),
          color: tone,
          size: 21,
        ),
      ),
      title: Text(
        notice.document.title,
        style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : null),
      ),
      subtitle: Text(
        notice.kind == NoticeKind.bin
            ? 'Leaves the bin for good in ${notice.days} '
                  '${notice.days == 1 ? 'day' : 'days'}'
            : expiryLabel(notice.days),
      ),
      trailing: isUnread
          ? Badge(backgroundColor: context.colors.tertiary, smallSize: 9)
          : null,
      onTap: () => _open(context),
    );
  }
}
