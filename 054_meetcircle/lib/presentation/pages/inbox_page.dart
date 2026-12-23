import 'package:meetcircle/core/core.dart';

import '../../domain/inbox.dart';
import '../cubits/events_cubit.dart';
import '../cubits/meet_settings_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';
import 'circle_page.dart';
import 'event_page.dart';

/// Everything newer counts as unread. Before the first visit that is one day.
DateTime _seenAt(MeetSettings settings) =>
    settings.inboxSeenAt ?? DateTime.now().subtract(const Duration(days: 1));

/// Muted events, circles and people stay out of the inbox.
List<Notice> _notices(BuildContext context) {
  final safety = context.watch<SafetyCubit>();
  return buildInbox(
    events: context.watch<EventsCubit>().items.where(
      (e) => !safety.isMuted(e.id) && !safety.isMuted(e.circleId ?? ''),
    ),
    circles: context.watch<CirclesCubit>().items.where(
      (c) => !safety.isMuted(c.id),
    ),
    now: DateTime.now(),
    reminderLead: context.watch<MeetSettingsCubit>().state.reminderLead,
    isBlocked: (id) => safety.isBlocked(id) || safety.isMuted(id),
  );
}

/// Badge count of the inbox tab.
int unseenNotices(BuildContext context) {
  final seen = _seenAt(context.watch<MeetSettingsCubit>().state);
  return _notices(context).where((n) => n.at.isAfter(seen)).length;
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<MembersCubit>();
    final cubit = context.watch<MeetSettingsCubit>();
    final seen = _seenAt(cubit.state);
    final notices = _notices(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          TextButton(
            onPressed: notices.any((n) => n.at.isAfter(seen))
                ? cubit.markInboxSeen
                : null,
            child: const Text('Mark all read'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_outlined,
              title: 'Nothing new',
              message:
                  'Reminders, changes and answers to your events land here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: notices.length,
              itemBuilder: (_, i) =>
                  _NoticeTile(notices[i], isNew: notices[i].at.isAfter(seen)),
            ),
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile(this.notice, {required this.isNew});

  final Notice notice;
  final bool isNew;

  (IconData, Color, String, String) _content(BuildContext context) {
    final event = notice.event;
    final title = event?.title ?? '';
    final actor = notice.actorId == null ? '' : context.nameOf(notice.actorId!);
    final teal = context.colors.tertiary;
    const amber = Color(0xFFB45309);
    return switch (notice.kind) {
      NoticeKind.reminder => (
        Icons.alarm_rounded,
        context.colors.primary,
        '$title is ${dayLabel(event!.startsAt).toLowerCase()} at '
            '${Fmt.time(event.startsAt)}',
        '${event.place.name}, ${event.place.address}',
      ),
      NoticeKind.promoted => (
        Icons.celebration_rounded,
        teal,
        'You got a seat at $title',
        'Someone gave up theirs. See you there.',
      ),
      NoticeKind.announcement => (
        Icons.campaign_rounded,
        context.colors.primary,
        '$actor about $title',
        notice.text,
      ),
      NoticeKind.changed => (
        Icons.update_rounded,
        amber,
        '$title was changed',
        'Now ${dayLabel(event!.startsAt)}, ${timeRange(event)} at '
            '${event.place.name}',
      ),
      NoticeKind.cancelled => (
        Icons.event_busy_rounded,
        context.colors.error,
        '$title is cancelled',
        notice.text,
      ),
      NoticeKind.review => (
        Icons.star_rounded,
        const Color(0xFFF5A524),
        'How was $title?',
        'Leave a review within two weeks.',
      ),
      NoticeKind.answer => (
        Icons.how_to_reg_rounded,
        teal,
        '$actor ${switch (notice.text) {
          'maybe' => 'might come to',
          'waitlist' => 'joined the waitlist of',
          _ => 'is coming to',
        }} $title',
        dayLabel(event!.startsAt),
      ),
      NoticeKind.question => (
        Icons.chat_bubble_rounded,
        const Color(0xFF1D4ED8),
        '$actor wrote on $title',
        notice.text,
      ),
      NoticeKind.joinRequest => (
        Icons.group_add_rounded,
        const Color(0xFF6D28D9),
        '$actor wants to join ${notice.circle!.name}',
        notice.text,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (icon, color, title, detail) = _content(context);
    return InkWell(
      onTap: () => context.push<void>(
        notice.circle != null
            ? CirclePage(id: notice.circle!.id)
            : EventPage(id: notice.event!.id),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 11, 20, 11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleSmall),
                  if (detail.isNotEmpty)
                    Text(
                      detail,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 2),
                  Text(
                    Fmt.ago(notice.at),
                    style: context.text.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isNew)
              Padding(
                padding: const EdgeInsets.only(left: 10, top: 6),
                child: Badge(
                  smallSize: 9,
                  backgroundColor: context.colors.primary,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
