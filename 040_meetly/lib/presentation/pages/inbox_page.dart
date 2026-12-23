import 'package:meetly/core/core.dart';

import '../../domain/inbox.dart';
import '../../domain/live_session.dart';
import '../meeting_context.dart';
import '../widgets/action_tile.dart';
import 'live_page.dart';
import 'meeting_page.dart';

/// Open notices. Subscribes the caller.
List<Notice> watchInbox(BuildContext context) => buildInbox(
  context.watchMeetings(),
  now: DateTime.now(),
  agendaHours: context.prefs.agendaHours,
);

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notices = watchInbox(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Inbox')),
      body: notices.isEmpty
          ? const EmptyState(
              icon: Icons.inbox_rounded,
              title: 'All clear',
              message:
                  'Meetings to wrap up, missing agendas and late actions '
                  'appear here.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                for (final kind in NoticeKind.values)
                  if (notices.where((n) => n.kind == kind).toList()
                      case final group when group.isNotEmpty) ...[
                    SectionHeader(
                      kind.label,
                      padding: const EdgeInsets.only(top: 18, bottom: 10),
                    ),
                    ListCard(
                      children: [
                        for (final notice in group)
                          if (notice.action case final action?)
                            ActionTile(
                              meeting: notice.meeting,
                              action: action,
                              showMeeting: true,
                            )
                          else
                            _MeetingNotice(notice: notice),
                      ],
                    ),
                  ],
              ],
            ),
    );
  }
}

class _MeetingNotice extends StatelessWidget {
  const _MeetingNotice({required this.notice});

  final Notice notice;

  @override
  Widget build(BuildContext context) {
    final meeting = notice.meeting;
    final (icon, trailing) = switch (notice.kind) {
      NoticeKind.close => (
        Icons.assignment_late_outlined,
        TextButton(
          onPressed: () => context.updateWithUndo(
            meeting,
            closeAsPlanned(meeting),
            '${meeting.title} closed',
          ),
          child: const Text('Close'),
        ),
      ),
      NoticeKind.running => (
        Icons.graphic_eq_rounded,
        const Icon(Icons.chevron_right_rounded),
      ),
      _ => (
        Icons.playlist_add_rounded,
        const Icon(Icons.chevron_right_rounded),
      ),
    };
    return ListTile(
      leading: Icon(icon, color: context.colors.primary),
      title: Text(meeting.title),
      subtitle: Text('${dayLabel(meeting.start)}, ${timeSpan(meeting)}'),
      trailing: trailing,
      onTap: () => context.push<void>(
        notice.kind == NoticeKind.running
            ? LivePage(meetingId: meeting.id)
            : MeetingPage(meetingId: meeting.id),
      ),
    );
  }
}
