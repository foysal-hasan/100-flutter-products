import 'package:bookclub/core/core.dart';

import '../../domain/club.dart';
import '../../domain/meeting.dart';
import '../../domain/progress.dart';
import '../../domain/reading_room.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import '../widgets/meeting_tile.dart';
import 'club_page.dart';
import 'edit_meeting_page.dart';
import 'member_page.dart';

class MeetingPage extends StatelessWidget {
  const MeetingPage({super.key, required this.meetingId});

  final String meetingId;

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final meeting = room.meetings.where((m) => m.id == meetingId).firstOrNull;
    final club = room.club(meeting?.clubId);
    if (meeting == null || club == null) return const Scaffold();
    final now = DateTime.now();
    final isPast = !meeting.endsAt.isAfter(now);
    final canManage =
        !isPast &&
        !meeting.cancelled &&
        (meeting.createdById == room.meId || club.hostId == room.meId);
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (canManage) ...[
            IconButton(
              tooltip: 'Edit meeting',
              onPressed: () =>
                  context.push<void>(EditMeetingPage(editing: meeting)),
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              tooltip: 'Cancel meeting',
              onPressed: () => context.cancelMeeting(meeting),
              icon: const Icon(Icons.event_busy_outlined),
            ),
          ],
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          InkWell(
            onTap: () => context.push<void>(ClubPage(clubId: club.id)),
            child: Text(
              club.name,
              style: context.text.titleSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(meeting.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.lg),
          if (meeting.cancelled)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.lg),
              child: Pill(
                'This meeting is cancelled',
                icon: Icons.event_busy_rounded,
                color: context.colors.error,
              ),
            ),
          Row(
            children: [
              DateBlock(meeting.startsAt, isMuted: meeting.cancelled || isPast),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${Fmt.pattern('EEEE', meeting.startsAt)}, ${Fmt.time(meeting.startsAt)} to ${Fmt.time(meeting.endsAt)}',
                      style: context.text.titleMedium,
                    ),
                    Text(meeting.place),
                    Text(
                      countdown(meeting.startsAt, now),
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!isPast && !meeting.cancelled && club.joined) ...[
            const SizedBox(height: Gap.xl),
            meeting.going
                ? OutlinedButton.icon(
                    onPressed: () => context.toggleGoing(meeting),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('You are going'),
                  )
                : FilledButton(
                    onPressed: () => context.toggleGoing(meeting),
                    child: const Text('Count me in'),
                  ),
            if (meeting.readTo != null)
              _Homework(club: club, meeting: meeting, room: room),
          ],
          if (meeting.agenda.isNotEmpty) ...[
            const SectionHeader('To talk about'),
            for (final (i, topic) in meeting.agenda.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text(
                        '${i + 1}',
                        style: context.text.titleLarge?.copyWith(
                          color: context.colors.primary,
                          height: 1.1,
                        ),
                      ),
                    ),
                    Expanded(child: Text(topic, style: context.text.bodyLarge)),
                  ],
                ),
              ),
          ],
          SectionHeader(
            isPast
                ? '${meeting.attendance} came'
                : '${meeting.attendance} going',
          ),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              if (meeting.going)
                Chip(
                  avatar: Avatar(context.myName, size: 24),
                  label: const Text('You'),
                ),
              for (final id in meeting.guestIds)
                if (id != room.meId && !room.isBlocked(id))
                  ActionChip(
                    avatar: Avatar(context.nameOf(room, id), size: 24),
                    label: Text(context.nameOf(room, id)),
                    onPressed: () =>
                        context.push<void>(MemberPage(memberId: id)),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What is left to read before the meeting.
class _Homework extends StatelessWidget {
  const _Homework({
    required this.club,
    required this.meeting,
    required this.room,
  });

  final Club club;
  final Meeting meeting;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final page = room.pageOf(club.bookId);
    final left = meeting.readTo! - page;
    final isReady = left <= 0;
    return Padding(
      padding: const EdgeInsets.only(top: Gap.md),
      child: AppCard(
        child: Row(
          children: [
            ProgressRing(
              value: page / meeting.readTo!,
              size: 48,
              thickness: 6,
              child: Icon(
                isReady ? Icons.check_rounded : Icons.auto_stories_rounded,
                size: 20,
              ),
            ),
            const SizedBox(width: Gap.lg),
            Expanded(
              child: Text(
                isReady
                    ? 'You are ready. You have read past page ${meeting.readTo}.'
                    : 'Read to page ${meeting.readTo}. That is ${dailyTarget(left, meeting.startsAt, DateTime.now())} pages a day.',
                style: context.text.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
