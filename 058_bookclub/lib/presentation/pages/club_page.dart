import 'package:bookclub/core/core.dart';

import '../../domain/book.dart';
import '../../domain/club.dart';
import '../../domain/meeting.dart';
import '../../domain/reading_room.dart';
import '../room_actions.dart';
import '../room_scope.dart';
import '../widgets/book_cover.dart';
import '../widgets/club_talk.dart';
import '../widgets/meeting_tile.dart';
import '../widgets/next_book_vote.dart';
import '../widgets/plan_timeline.dart';
import '../widgets/reading_card.dart';
import 'book_page.dart';
import 'edit_club_page.dart';
import 'edit_meeting_page.dart';
import 'member_page.dart';

enum ClubTab {
  read('Read'),
  talk('Talk'),
  vote('Next book'),
  people('People');

  const ClubTab(this.label);

  final String label;
}

class ClubPage extends StatefulWidget {
  const ClubPage({super.key, required this.clubId, this.tab = ClubTab.read});

  final String clubId;
  final ClubTab tab;

  @override
  State<ClubPage> createState() => _ClubPageState();
}

class _ClubPageState extends State<ClubPage> {
  late ClubTab _tab = widget.tab;

  @override
  Widget build(BuildContext context) {
    final room = context.watchRoom();
    final club = room.club(widget.clubId);
    final book = room.book(club?.bookId);
    if (club == null || book == null) return const Scaffold();
    final isHost = club.hostId == room.meId;
    return Scaffold(
      appBar: AppBar(
        actions: [
          if (isHost)
            IconButton(
              tooltip: 'Edit club',
              onPressed: () => context.push<void>(EditClubPage(editing: club)),
              icon: const Icon(Icons.edit_outlined),
            )
          else if (club.joined)
            IconButton(
              tooltip: 'Leave club',
              onPressed: () => context.toggleClub(club),
              icon: const Icon(Icons.logout_rounded),
            ),
          const SizedBox(width: Gap.sm),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          _ClubHeader(club: club, book: book),
          const SizedBox(height: Gap.lg),
          if (!club.joined)
            FilledButton(
              onPressed: () => context.toggleClub(club),
              child: const Text('Join this club'),
            ),
          const SizedBox(height: Gap.md),
          ChoiceChips<ClubTab>(
            values: ClubTab.values,
            selected: _tab,
            labelOf: (t) => t.label,
            onSelected: (t) => setState(() => _tab = t),
          ),
          const SizedBox(height: Gap.lg),
          switch (_tab) {
            ClubTab.read => _ReadTab(club: club, book: book, room: room),
            ClubTab.talk => ClubTalk(club: club, room: room),
            ClubTab.vote => NextBookVote(club: club, room: room),
            ClubTab.people => _PeopleTab(club: club, room: room),
          },
        ],
      ),
    );
  }
}

class _ClubHeader extends StatelessWidget {
  const _ClubHeader({required this.club, required this.book});

  final Club club;
  final Book book;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      GestureDetector(
        onTap: () => context.push<void>(BookPage(bookId: book.id)),
        child: BookCover(book: book, width: 92),
      ),
      const SizedBox(width: 18),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(club.name, style: context.text.headlineSmall),
            const SizedBox(height: 4),
            Text(club.about, style: context.text.bodyMedium),
            const SizedBox(height: Gap.sm),
            Text(
              '${club.members} readers · ${club.genre}',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _ReadTab extends StatelessWidget {
  const _ReadTab({required this.club, required this.book, required this.room});

  final Club club;
  final Book book;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final meetings = upcoming(room.meetingsOf(club.id), DateTime.now());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Now reading ${book.title}', style: context.text.titleLarge),
        const SizedBox(height: Gap.md),
        if (club.joined) ReadingCard(book: book, room: room),
        if (club.plan.isNotEmpty) ...[
          const SectionHeader('Reading plan'),
          PlanTimeline(club: club, page: room.pageOf(book.id)),
        ],
        SectionHeader(
          'Meetings',
          actionLabel: club.joined ? 'Schedule' : null,
          onAction: () => context.push<void>(EditMeetingPage(clubId: club.id)),
        ),
        if (meetings.isEmpty) const Text('Nothing planned yet.'),
        for (final m in meetings) MeetingTile(meeting: m),
      ],
    );
  }
}

class _PeopleTab extends StatelessWidget {
  const _PeopleTab({required this.club, required this.room});

  final Club club;
  final ReadingRoom room;

  @override
  Widget build(BuildContext context) {
    final ids = {
      club.hostId,
      ...club.memberIds,
      if (club.joined) room.meId,
    }.where((id) => !room.isBlocked(id)).toList();
    final past = [for (final id in club.pastBookIds.reversed) ?room.book(id)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final id in ids)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Avatar(context.nameOf(room, id), size: 42),
            title: Text(
              '${context.nameOf(room, id)}${id == room.meId ? ' (you)' : ''}',
            ),
            subtitle: Text(
              id == club.hostId ? 'Host' : room.member(id)?.bio ?? 'Reader',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: id == room.meId
                ? null
                : () => context.push<void>(MemberPage(memberId: id)),
          ),
        if (club.members > ids.length)
          Padding(
            padding: const EdgeInsets.only(top: Gap.sm),
            child: Text(
              'and ${club.members - ids.length} more readers',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
        if (past.isNotEmpty) ...[
          const SectionHeader('Read together'),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              for (final b in past)
                GestureDetector(
                  onTap: () => context.push<void>(BookPage(bookId: b.id)),
                  child: BookCover(book: b, width: 76),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
