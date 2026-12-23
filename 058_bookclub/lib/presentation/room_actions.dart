import 'package:bookclub/core/core.dart';

import '../domain/book.dart';
import '../domain/club.dart';
import '../domain/meeting.dart';
import '../domain/people.dart';
import '../domain/progress.dart';
import 'room_scope.dart';

/// User actions shared by several screens.
extension RoomActions on BuildContext {
  CollectionCubit<ShelfEntry> get _shelf => read();
  CollectionCubit<ReadingSession> get _sessions => read();
  CollectionCubit<Club> get _clubs => read();
  CollectionCubit<Meeting> get _meetings => read();
  CollectionCubit<Bond> get _bonds => read();

  /// Logs a sitting that ended on [toPage] and moves the bookmark.
  void logReading(Book book, int toPage, {int minutes = 0}) {
    final shelf = _shelf;
    final sessions = _sessions;
    final now = DateTime.now();
    final before =
        shelf.byId(book.id) ??
        ShelfEntry(bookId: book.id, status: ShelfStatus.want, addedAt: now);
    final isNew = shelf.byId(book.id) == null;
    final target = toPage.clamp(0, book.pages);
    if (target <= before.page) {
      return toast('You are already on page ${before.page}');
    }
    final after = moveTo(before, book, target, now);
    isNew ? shelf.add(after) : shelf.update(after);
    final session = ReadingSession(
      id: newId(),
      bookId: book.id,
      fromPage: before.page,
      toPage: target,
      minutes: minutes,
      at: now,
    );
    sessions.add(session);
    showUndo(
      ScaffoldMessenger.of(this),
      after.status == ShelfStatus.finished
          ? 'You finished ${book.title}'
          : '${session.pages} pages logged',
      () {
        sessions.remove(session.id);
        isNew ? shelf.remove(book.id) : shelf.update(before);
      },
    );
  }

  void setStatus(Book book, ShelfStatus status) {
    final now = DateTime.now();
    final current = _shelf.byId(book.id);
    if (current == null) {
      _shelf.add(
        ShelfEntry(
          bookId: book.id,
          status: status,
          addedAt: now,
          page: status == ShelfStatus.finished ? book.pages : 0,
          finishedAt: status == ShelfStatus.finished ? now : null,
        ),
      );
    } else if (status == ShelfStatus.finished) {
      _shelf.update(moveTo(current, book, book.pages, now));
    } else {
      final reopened = current.page >= book.pages ? 0 : current.page;
      _shelf.update(
        current.copyWith(
          status: status,
          page: reopened,
          finishedAt: () => null,
        ),
      );
    }
    toast('${book.title}: ${status.label.toLowerCase()}');
  }

  void removeFromShelf(ShelfEntry entry) {
    final cubit = _shelf..remove(entry.id);
    showUndo(
      ScaffoldMessenger.of(this),
      'Taken off your shelf',
      () => cubit.add(entry),
    );
  }

  Future<void> toggleClub(Club club) async {
    if (!club.joined) {
      _clubs.update(club.copyWith(joined: true));
      if (_shelf.byId(club.bookId) == null) {
        _shelf.add(
          ShelfEntry(
            bookId: club.bookId,
            status: ShelfStatus.reading,
            addedAt: DateTime.now(),
          ),
        );
      }
      return toast('Welcome. The current book is on your shelf.');
    }
    if (club.hostId == meId) return toast('A host cannot leave the club');
    final confirmed = await confirm(
      title: 'Leave ${club.name}?',
      message: 'Your pages, notes and rating stay on your shelf.',
      action: 'Leave',
    );
    if (confirmed && mounted) _clubs.update(club.copyWith(joined: false));
  }

  void vote(Nomination item, Iterable<Nomination> clubItems) {
    final problem = voteProblem(item, clubItems);
    if (problem != null) return toast(problem);
    read<CollectionCubit<Nomination>>().update(
      item.withVote(voted: !item.voted),
    );
  }

  /// Host action: ends the vote and starts [weeks] of reading the winner.
  void startBook(Club club, Nomination winner, Book book, int weeks) {
    final nominations = read<CollectionCubit<Nomination>>();
    for (final n
        in nominations.items.where((n) => n.clubId == club.id).toList()) {
      nominations.remove(n.id);
    }
    _clubs.update(
      club.copyWith(
        bookId: book.id,
        plan: weeklyPlan(book.pages, weeks, DateTime.now()),
        pastBookIds: [...club.pastBookIds, club.bookId],
      ),
    );
    if (_shelf.byId(book.id) == null) {
      _shelf.add(
        ShelfEntry(
          bookId: book.id,
          status: ShelfStatus.reading,
          addedAt: DateTime.now(),
        ),
      );
    }
    toast('${club.name} is now reading ${book.title}');
  }

  /// Says yes or no to a meeting and warns about overlaps.
  Future<void> toggleGoing(Meeting meeting) async {
    if (meeting.going) {
      _meetings.update(meeting.copyWith(going: false));
      return;
    }
    final clash = clashWith(meeting, _meetings.items);
    if (clash != null &&
        !await confirm(
          title: 'Two meetings at once',
          message:
              'You already said yes to "${clash.title}" at ${Fmt.time(clash.startsAt)}. Go to both?',
          action: 'Say yes anyway',
        )) {
      return;
    }
    _meetings.update(meeting.copyWith(going: true));
  }

  Future<void> cancelMeeting(Meeting meeting) async {
    final cubit = _meetings;
    final confirmed = await confirm(
      title: 'Cancel this meeting?',
      message: '${meeting.attendance} people said yes. They will see it.',
      action: 'Cancel meeting',
    );
    if (!confirmed || !mounted) return;
    cubit.update(meeting.copyWith(cancelled: true));
    showUndo(
      ScaffoldMessenger.of(this),
      'Meeting cancelled',
      () => cubit.update(meeting),
    );
  }

  void deleteNote(Note note) {
    final cubit = read<CollectionCubit<Note>>()..remove(note.id);
    showUndo(ScaffoldMessenger.of(this), 'Note deleted', () => cubit.add(note));
  }

  void deletePost(ClubPost post) {
    final cubit = read<CollectionCubit<ClubPost>>()..remove(post.id);
    showUndo(ScaffoldMessenger.of(this), 'Post deleted', () => cubit.add(post));
  }

  void setBond(Member member, BondKind kind, {required bool on}) {
    final cubit = _bonds;
    if (on) {
      for (final b in cubit.items.toList()) {
        if (b.memberId == member.id && bondsReplacedBy(kind).contains(b.kind)) {
          cubit.remove(b.id);
        }
      }
      cubit.add(Bond(memberId: member.id, kind: kind, since: DateTime.now()));
    } else {
      cubit.remove('${kind.name}_${member.id}');
    }
    final name = member.name;
    toast(switch ((kind, on)) {
      (BondKind.follow, true) => 'Following $name',
      (BondKind.follow, false) => 'Unfollowed $name',
      (BondKind.mute, true) => '$name is muted',
      (BondKind.mute, false) => '$name is no longer muted',
      (BondKind.block, true) => '$name is blocked',
      (BondKind.block, false) => '$name is unblocked',
    });
  }

  Future<void> confirmBlock(Member member) async {
    final confirmed = await confirm(
      title: 'Block ${member.name}?',
      message:
          'Their posts disappear from every club, and a follow ends. They are not told.',
      action: 'Block',
    );
    if (confirmed && mounted) setBond(member, BondKind.block, on: true);
  }

  void fileReport(Report report) {
    read<CollectionCubit<Report>>().add(report);
    toast('Thanks. Our safety team will take a look.');
  }
}
