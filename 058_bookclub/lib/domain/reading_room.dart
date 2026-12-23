import 'package:bookclub/core/core.dart';

import 'book.dart';
import 'club.dart';
import 'meeting.dart';
import 'people.dart';
import 'progress.dart';

/// Read-only snapshot of books, clubs and people for the signed-in reader.
class ReadingRoom {
  ReadingRoom({
    required this.meId,
    this.books = const [],
    this.shelf = const [],
    this.sessions = const [],
    this.notes = const [],
    this.clubs = const [],
    this.posts = const [],
    this.nominations = const [],
    this.meetings = const [],
    this.members = const [],
    this.bonds = const [],
    this.reports = const [],
  });

  final String meId;
  final List<Book> books;
  final List<ShelfEntry> shelf;
  final List<ReadingSession> sessions;
  final List<Note> notes;
  final List<Club> clubs;
  final List<ClubPost> posts;
  final List<Nomination> nominations;
  final List<Meeting> meetings;
  final List<Member> members;
  final List<Bond> bonds;
  final List<Report> reports;

  late final _books = {for (final b in books) b.id: b};
  late final _shelf = {for (final e in shelf) e.bookId: e};
  late final _clubs = {for (final c in clubs) c.id: c};
  late final _members = {for (final m in members) m.id: m};
  late final _bonds = {for (final b in bonds) b.id: b};
  late final _reported = {for (final r in reports) r.targetId};

  Book? book(String? id) => _books[id];
  ShelfEntry? entry(String? bookId) => _shelf[bookId];
  Club? club(String? id) => _clubs[id];
  Member? member(String? id) => _members[id];

  Bond? bond(String memberId, BondKind kind) =>
      _bonds['${kind.name}_$memberId'];

  bool isBlocked(String id) => bond(id, BondKind.block) != null;
  bool isMuted(String id) => bond(id, BondKind.mute) != null;
  bool isFollowing(String id) => bond(id, BondKind.follow) != null;
  bool isQuiet(String id) => isBlocked(id) || isMuted(id);
  bool isReported(String id) => _reported.contains(id);

  List<Club> get myClubs => clubs.where((c) => c.joined).toList();

  int pageOf(String bookId) => entry(bookId)?.page ?? 0;

  List<ShelfEntry> onShelf(ShelfStatus status) =>
      shelf.where((e) => e.status == status && book(e.bookId) != null).toList();

  List<ReadingSession> sessionsOf(String bookId) =>
      sessions.where((s) => s.bookId == bookId).toList()
        ..sort((a, b) => b.at.compareTo(a.at));

  /// Posts about the club's current book without hidden people or reports.
  List<ClubPost> talkOf(Club club, {String? parentId}) => [
    for (final p in posts)
      if (p.clubId == club.id &&
          p.bookId == club.bookId &&
          p.parentId == parentId &&
          !isQuiet(p.authorId) &&
          !isReported(p.id))
        p,
  ];

  List<Nomination> nominationsOf(String clubId) =>
      rankNominations(nominations.where((n) => n.clubId == clubId));

  List<Meeting> get myMeetings =>
      meetings.where((m) => club(m.clubId)?.joined ?? false).toList();

  List<Meeting> meetingsOf(String clubId) =>
      meetings.where((m) => m.clubId == clubId).toList();

  /// Clubs the user shares with [memberId].
  List<Club> sharedClubs(String memberId) => clubs
      .where(
        (c) =>
            c.joined &&
            (c.memberIds.contains(memberId) || c.hostId == memberId),
      )
      .toList();
}

enum NewsKind {
  reply('replied to you', Icons.reply_rounded),
  post('shared a thought', Icons.chat_bubble_rounded),
  meetingSoon('Meeting coming up', Icons.event_rounded),
  cancelled('Meeting cancelled', Icons.event_busy_rounded),
  behind('Behind the plan', Icons.schedule_rounded),
  leading('New front runner', Icons.how_to_vote_rounded),
  finished('Book finished', Icons.celebration_rounded);

  const NewsKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

class NewsItem extends Equatable {
  const NewsItem({
    required this.id,
    required this.kind,
    required this.at,
    required this.text,
    this.actorId,
    this.clubId,
    this.meetingId,
    this.bookId,
  });

  final String id;
  final NewsKind kind;
  final DateTime at;
  final String text;
  final String? actorId;
  final String? clubId;
  final String? meetingId;
  final String? bookId;

  @override
  List<Object?> get props => [
    id,
    kind,
    at,
    text,
    actorId,
    clubId,
    meetingId,
    bookId,
  ];
}

/// What happened in the reader's clubs, newest first. Text of posts beyond the
/// reader's page is never quoted.
List<NewsItem> buildNews(ReadingRoom room, DateTime now) {
  final items = <NewsItem>[];
  final posts = {for (final p in room.posts) p.id: p};
  for (final p in room.posts) {
    final club = room.club(p.clubId);
    if (club == null || !club.joined || p.authorId == room.meId) continue;
    if (room.isQuiet(p.authorId) || room.isReported(p.id)) continue;
    final isReply = posts[p.parentId]?.authorId == room.meId;
    if (!isReply && (p.parentId != null || !room.isFollowing(p.authorId))) {
      continue;
    }
    items.add(
      NewsItem(
        id: 'post_${p.id}',
        kind: isReply ? NewsKind.reply : NewsKind.post,
        at: p.createdAt,
        actorId: p.authorId,
        clubId: club.id,
        text: p.isSpoilerFor(room.meId, room.pageOf(p.bookId))
            ? 'Waits for you on page ${p.page} in ${club.name}'
            : p.body,
      ),
    );
  }
  for (final m in room.myMeetings) {
    final club = room.club(m.clubId)!;
    final left = m.startsAt.difference(now);
    if (m.cancelled && m.endsAt.isAfter(now)) {
      items.add(
        NewsItem(
          id: 'cancelled_${m.id}',
          kind: NewsKind.cancelled,
          at: now.subtract(const Duration(hours: 1)),
          meetingId: m.id,
          text: '${m.title}, ${Fmt.weekday(m.startsAt)}',
        ),
      );
    } else if (m.going && !left.isNegative && left.inHours < 72) {
      items.add(
        NewsItem(
          id: 'soon_${m.id}',
          kind: NewsKind.meetingSoon,
          at: m.startsAt.subtract(const Duration(hours: 72)),
          meetingId: m.id,
          text:
              '${countdown(m.startsAt, now)} at ${Fmt.time(m.startsAt)}: ${m.title}, ${club.name}',
        ),
      );
    }
  }
  for (final club in room.myClubs) {
    final book = room.book(club.bookId);
    final status = planStatus(club.plan, room.pageOf(club.bookId), now);
    if (book != null && status.state == PlanState.behind) {
      items.add(
        NewsItem(
          id: 'behind_${club.id}_${status.next!.page}',
          kind: NewsKind.behind,
          at: status.next!.due,
          clubId: club.id,
          text:
              '${status.pagesOff} pages to catch up with ${club.name} in ${book.title}',
        ),
      );
    }
    final ranked = room.nominationsOf(club.id);
    if (ranked.length > 1 && ranked.first.votes > ranked[1].votes) {
      final top = ranked.first;
      items.add(
        NewsItem(
          id: 'leading_${club.id}_${top.id}',
          kind: NewsKind.leading,
          at: top.createdAt.add(const Duration(hours: 20)),
          clubId: club.id,
          text:
              '${room.book(top.bookId)?.title} leads the vote in ${club.name}',
        ),
      );
    }
  }
  for (final e in room.onShelf(ShelfStatus.finished)) {
    if (e.finishedAt == null || now.difference(e.finishedAt!).inDays > 30) {
      continue;
    }
    items.add(
      NewsItem(
        id: 'finished_${e.bookId}',
        kind: NewsKind.finished,
        at: e.finishedAt!,
        bookId: e.bookId,
        text: e.rating == 0
            ? 'How was ${room.book(e.bookId)!.title}? Leave a rating.'
            : 'You finished ${room.book(e.bookId)!.title}',
      ),
    );
  }
  return items..sort((a, b) => b.at.compareTo(a.at));
}

/// Pages read on each of the last [days] days, oldest first.
List<({DateTime day, int pages})> recentDays(
  Iterable<ReadingSession> sessions,
  DateTime now, {
  int days = 7,
}) {
  final byDay = pagesByDay(sessions);
  return [
    for (var i = days - 1; i >= 0; i--)
      () {
        final day = DateTime(now.year, now.month, now.day - i);
        return (day: day, pages: byDay[day] ?? 0);
      }(),
  ];
}
