import 'package:parcelo/core/core.dart';

import '../../domain/claim.dart';
import '../../domain/notice.dart';
import '../../domain/shipment.dart';
import '../cubits/prefs_cubit.dart';
import '../widgets/common.dart';
import 'claim_page.dart';
import 'shipment_page.dart';

bool _isUnread(Notice notice, Set<String> read) =>
    !read.contains(notice.id) && notice.isFreshAt(DateTime.now());

List<Notice> _noticesOf(BuildContext context) => buildNotices(
  shipments: context.watch<CollectionCubit<Shipment>>().items,
  claims: context.watch<CollectionCubit<Claim>>().items,
  now: DateTime.now(),
  onlyImportant: context.prefs.onlyImportant,
);

/// App-bar bell with the number of unread notices.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final unread = _noticesOf(context).where((n) => _isUnread(n, read)).length;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: IconButton(
        tooltip: 'Updates',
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
    final hasUnread = notices.any((n) => _isUnread(n, read));
    final byDay = <DateTime, List<Notice>>{};
    for (final notice in notices) {
      byDay.putIfAbsent(notice.at.dateOnly, () => []).add(notice);
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Updates'),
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
              icon: Icons.notifications_off_outlined,
              title: 'No updates',
              message: 'Scans from the last seven days appear here.',
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                for (final MapEntry(key: day, value: items)
                    in byDay.entries) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                    child: Text(
                      day == DateTime.now().dateOnly
                          ? 'Today'
                          : Fmt.weekday(day),
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  for (final notice in items)
                    _NoticeTile(
                      notice: notice,
                      isUnread: _isUnread(notice, read),
                    ),
                ],
              ],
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
      notice.claimId == null
          ? ShipmentPage(shipmentId: notice.shipmentId)
          : ClaimPage(claimId: notice.claimId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tone = switch (notice.kind) {
      NoticeKind.late => context.colors.error,
      NoticeKind.action => readable(context, amberInk),
      NoticeKind.claim => readable(context, const Color(0xFF6D45B8)),
      NoticeKind.scan => readable(context, const Color(0xFF0F766E)),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.13),
        child: Icon(
          switch (notice.kind) {
            NoticeKind.scan => Icons.local_shipping_outlined,
            NoticeKind.action => Icons.front_hand_outlined,
            NoticeKind.late => Icons.schedule_rounded,
            NoticeKind.claim => Icons.gavel_rounded,
          },
          size: 21,
          color: tone,
        ),
      ),
      title: Text(
        notice.title,
        style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : null),
      ),
      subtitle: Text(notice.body),
      trailing: isUnread
          ? Badge(backgroundColor: context.colors.primary, smallSize: 9)
          : null,
      onTap: () => _open(context),
    );
  }
}
