import 'package:calendo/core/core.dart';

import '../../domain/event.dart';
import '../../domain/inbox.dart';
import '../calendar_context.dart';
import '../cubits/dismissed_cubit.dart';
import 'event_detail_page.dart';

/// Open notices for the next two weeks. Subscribes the caller.
List<Notice> watchInbox(BuildContext context) {
  final now = DateTime.now();
  return buildInbox(
    context.occurrences(now.dateOnly, addDays(now, 15)),
    now: now,
    dismissed: context.watch<DismissedCubit>().state,
  );
}

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  void _dismiss(BuildContext context, List<Notice> notices) {
    final cubit = context.read<DismissedCubit>();
    final ids = [for (final n in notices) n.id];
    cubit.dismiss(ids);
    context.undoable(
      ids.length == 1 ? 'Dismissed' : '${ids.length} dismissed',
      () => cubit.restore(ids),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notices = watchInbox(context);
    final clearable = notices
        .where((n) => n.kind != NoticeKind.invitation)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inbox'),
        actions: [
          if (clearable.isNotEmpty)
            TextButton(
              onPressed: () => _dismiss(context, clearable),
              child: const Text('Clear'),
            ),
        ],
      ),
      body: CollectionView<CalendarEvent>(
        builder: (context, _) => notices.isEmpty
            ? const EmptyState(
                icon: Icons.inbox_rounded,
                title: 'All caught up',
                message:
                    'Invitations, reminders, overlaps and missing replies '
                    'for the next two weeks appear here.',
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                children: [
                  for (final kind in NoticeKind.values)
                    if (notices.where((n) => n.kind == kind).toList()
                        case final group when group.isNotEmpty) ...[
                      SectionHeader(
                        kind.label,
                        padding: const EdgeInsets.only(top: 16, bottom: 10),
                      ),
                      for (final notice in group)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: kind == NoticeKind.invitation
                              ? _InvitationCard(notice: notice)
                              : _NoticeTile(
                                  notice: notice,
                                  onDismiss: () => _dismiss(context, [notice]),
                                ),
                        ),
                    ],
                ],
              ),
      ),
    );
  }
}

void _open(BuildContext context, CalendarEvent event) =>
    context.push<void>(EventDetailPage(eventId: event.id, start: event.start));

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({required this.notice});

  final Notice notice;

  void _reply(BuildContext context, Rsvp reply) {
    final cubit = context.read<CollectionCubit<CalendarEvent>>();
    final series = cubit.byId(notice.event.id);
    if (series == null) return;
    cubit.update(series.copyWith(response: reply));
    context.undoable('Replied: ${reply.label}', () => cubit.update(series));
  }

  @override
  Widget build(BuildContext context) {
    final event = notice.event;
    final organizer = context.contactName(event.organizerId);
    return AppCard(
      onTap: () => _open(context, event),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(organizer, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    Text(
                      '$organizer · ${Fmt.weekday(event.start)}, '
                      '${context.span(event)}',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              for (final (reply, label) in const [
                (Rsvp.declined, 'Decline'),
                (Rsvp.maybe, 'Maybe'),
                (Rsvp.accepted, 'Accept'),
              ])
                Expanded(
                  child: reply == Rsvp.accepted
                      ? FilledButton(
                          style: _compact,
                          onPressed: () => _reply(context, reply),
                          child: Text(label),
                        )
                      : OutlinedButton(
                          style: _compact,
                          onPressed: () => _reply(context, reply),
                          child: Text(label),
                        ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

const _compact = ButtonStyle(
  minimumSize: WidgetStatePropertyAll(Size(0, 42)),
  padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)),
);

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.onDismiss});

  final Notice notice;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final event = notice.event;
    final when = '${relativeDay(event.start)}, ${context.span(event)}';
    final (icon, color, body) = switch (notice.kind) {
      NoticeKind.conflict => (
        Icons.warning_amber_rounded,
        context.colors.tertiary,
        '$when overlaps ${notice.other!.title} at '
            '${context.clock(notice.other!.start)}',
      ),
      NoticeKind.awaiting => (
        Icons.hourglass_empty_rounded,
        context.colors.onSurfaceVariant,
        '$when · ${notice.pending == 1 ? '1 guest has' : '${notice.pending} guests have'} not replied',
      ),
      _ => (
        Icons.notifications_active_outlined,
        context.calendarColor(event.calendarId),
        [when, if (event.location.isNotEmpty) event.location].join(' · '),
      ),
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      onTap: () => _open(context, event),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  body,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Dismiss',
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 20),
          ),
        ],
      ),
    );
  }
}
