import 'package:worldclock/core/core.dart';

import '../../data/city_catalog.dart';
import '../../domain/alarm.dart';
import '../../domain/city.dart';
import '../../domain/meeting.dart';
import '../../domain/notice.dart';
import '../../domain/person.dart';
import '../cubits/prefs_cubit.dart';
import 'city_page.dart';
import 'meeting_page.dart';

List<Notice> _noticesOf(BuildContext context) {
  final prefs = context.prefs;
  return buildNotices(
    now: DateTime.now().toUtc(),
    cities: context.watch<CollectionCubit<City>>().items,
    people: context.watch<CollectionCubit<Person>>().items,
    meetings: context.watch<CollectionCubit<Meeting>>().items,
    home: prefs.home,
    cityOf: catalogCity,
    clock: prefs.clock,
  );
}

/// App-bar bell with the number of unread notices.
class InboxButton extends StatelessWidget {
  const InboxButton({super.key});

  @override
  Widget build(BuildContext context) {
    final read = context.prefs.readNotices;
    final unread = _noticesOf(
      context,
    ).where((n) => !read.contains(n.id)).length;
    return IconButton(
      tooltip: 'Updates',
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

  @override
  Widget build(BuildContext context) {
    final prefs = context.prefs;
    final notices = _noticesOf(context);
    final hasUnread = notices.any((n) => !prefs.readNotices.contains(n.id));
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
              title: 'Nothing to report',
              message:
                  'Meetings within a day and clock changes in the next four '
                  'months appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              separatorBuilder: (_, _) => const Divider(indent: 76),
              itemBuilder: (context, i) => _NoticeTile(
                notice: notices[i],
                isUnread: !prefs.readNotices.contains(notices[i].id),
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
      notice.meeting == null
          ? CityPage(cityId: notice.city!.id)
          : MeetingPage(meetingId: notice.meeting!.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tone = isUnread
        ? context.colors.tertiary
        : context.colors.onSurfaceVariant;
    final now = DateTime.now().toUtc();
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: tone.withValues(alpha: 0.14),
        child: Icon(
          switch (notice.kind) {
            NoticeKind.clockChange => Icons.update_rounded,
            NoticeKind.meetingSoon => Icons.event_rounded,
            NoticeKind.meetingShift => Icons.move_up_rounded,
          },
          color: tone,
          size: 22,
        ),
      ),
      title: Text(
        notice.title,
        style: TextStyle(fontWeight: isUnread ? FontWeight.w700 : null),
      ),
      subtitle: Text(notice.body),
      trailing: Text(
        notice.at.isAfter(now) ? untilLabel(now, notice.at) : 'Now',
        style: context.text.labelMedium?.copyWith(color: tone),
      ),
      onTap: () => _open(context),
    );
  }
}
