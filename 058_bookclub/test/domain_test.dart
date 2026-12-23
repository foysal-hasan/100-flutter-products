import 'package:bookclub/domain/book.dart';
import 'package:bookclub/domain/club.dart';
import 'package:bookclub/domain/meeting.dart';
import 'package:bookclub/domain/people.dart';
import 'package:bookclub/domain/progress.dart';
import 'package:bookclub/domain/reading_room.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 6, 15, 12);

DateTime day(int offset, [int hour = 0]) =>
    DateTime(2026, 6, 15 + offset, hour);

Book book({String id = 'b', int pages = 300}) => Book(
  id: id,
  title: 'Title $id',
  author: 'Author',
  pages: pages,
  genre: 'Mystery',
  color: Colors.brown,
  year: 2020,
  ratingSum: 9,
  ratingCount: 2,
);

ShelfEntry entry({
  String id = 'b',
  int page = 100,
  ShelfStatus status = ShelfStatus.reading,
  DateTime? finishedAt,
}) => ShelfEntry(
  bookId: id,
  status: status,
  addedAt: day(-30),
  page: page,
  finishedAt: finishedAt,
);

ReadingSession session(int days, int from, int to, [int minutes = 0]) =>
    ReadingSession(
      id: '$days-$from',
      bookId: 'b',
      fromPage: from,
      toPage: to,
      minutes: minutes,
      at: day(days, 20),
    );

Club club({
  List<Milestone> plan = const [],
  bool joined = true,
  List<String> past = const [],
}) => Club(
  id: 'c',
  name: 'Club',
  about: '',
  genre: 'Mystery',
  color: Colors.brown,
  bookId: 'b',
  hostId: 'host',
  joined: joined,
  plan: plan,
  pastBookIds: past,
);

ClubPost post(String id, String author, int page, {String? parent}) => ClubPost(
  id: id,
  clubId: 'c',
  bookId: 'b',
  authorId: author,
  body: 'Secret text',
  page: page,
  createdAt: day(-1),
  parentId: parent,
);

Nomination nomination(
  String id, {
  int votes = 0,
  bool voted = false,
  String by = 'x',
  int age = 1,
}) => Nomination(
  id: id,
  clubId: 'c',
  bookId: 'book_$id',
  byId: by,
  pitch: '',
  createdAt: day(-age),
  otherVotes: votes,
  voted: voted,
);

Meeting meeting(
  String id,
  DateTime start, {
  int minutes = 90,
  bool going = false,
  bool cancelled = false,
}) => Meeting(
  id: id,
  clubId: 'c',
  title: id,
  place: '',
  startsAt: start,
  createdById: 'x',
  minutes: minutes,
  going: going,
  cancelled: cancelled,
);

void main() {
  group('progress', () {
    test('page input must move forward and stay in the book', () {
      expect(pageProblem(null, entry(), book()), isNotNull);
      expect(pageProblem(100, entry(), book()), isNotNull);
      expect(pageProblem(301, entry(), book()), isNotNull);
      expect(pageProblem(300, entry(), book()), isNull);
    });

    test('the last page finishes a book, going back reopens it', () {
      final done = moveTo(entry(), book(), 300, now);
      expect(done.status, ShelfStatus.finished);
      expect(done.finishedAt, now);
      final reopened = moveTo(done, book(), 200, now);
      expect(reopened.status, ShelfStatus.reading);
      expect(reopened.finishedAt, isNull);
    });

    test('daily target rounds up and lands everything on the last day', () {
      expect(dailyTarget(101, day(10), now), 11);
      expect(dailyTarget(101, day(0, 23), now), 101);
      expect(dailyTarget(-5, day(3), now), 0);
    });

    test('speed ignores sittings without a timer', () {
      expect(pagesPerHour([session(-1, 0, 30, 60), session(-2, 30, 90)]), 30);
      expect(pagesPerHour([session(-2, 30, 90)]), isNull);
    });

    test('projection averages the days since the first recent sitting', () {
      final sessions = [session(-9, 0, 60), session(0, 60, 100)];
      expect(projectedFinish(50, sessions, now), day(5));
      expect(projectedFinish(0, sessions, now), isNull);
      expect(projectedFinish(50, [session(-20, 0, 60)], now), isNull);
    });

    test('streak keeps yesterday alive until today is over', () {
      expect(readingStreak([session(-1, 0, 1), session(-2, 1, 2)], now), 2);
      expect(readingStreak([session(-2, 0, 1)], now), 0);
    });

    test('year goal compares with the share of the year gone', () {
      final shelf = [
        for (var i = 0; i < 4; i++)
          entry(
            id: '$i',
            status: ShelfStatus.finished,
            finishedAt: DateTime(2026, 2, i + 1),
          ),
        entry(
          id: 'old',
          status: ShelfStatus.finished,
          finishedAt: DateTime(2025, 12, 31),
        ),
      ];
      final goal = yearGoal(shelf, 12, now);
      expect(goal.done, 4);
      expect(goal.lead, -1);
      expect(goal.summary, '1 book behind schedule');
      expect(yearGoal(shelf, 4, now).summary, 'Goal reached');
    });

    test('own rating joins the average', () {
      expect(book().rating(), 4.5);
      expect(book().rating(3), 4);
    });
  });

  group('reading plan', () {
    final plan = [
      Milestone(100, day(-2)),
      Milestone(200, day(5)),
      Milestone(300, day(12)),
    ];

    test('weekly plan ends on the last page', () {
      final steps = weeklyPlan(305, 4, now);
      expect(steps.map((m) => m.page), [76, 153, 229, 305]);
      expect(steps.first.due, day(7));
    });

    test('states follow the page', () {
      expect(planStatus(plan, 99, now).state, PlanState.behind);
      expect(planStatus(plan, 99, now).pagesOff, 1);
      expect(planStatus(plan, 150, now).state, PlanState.onTrack);
      expect(planStatus(plan, 150, now).next?.page, 200);
      expect(planStatus(plan, 220, now).state, PlanState.ahead);
      expect(planStatus(plan, 300, now).state, PlanState.done);
      expect(planStatus(const [], 3, now).state, PlanState.none);
    });

    test('a step due today is not missed yet', () {
      final today = [Milestone(100, day(0)), Milestone(200, day(7))];
      expect(planStatus(today, 40, now).state, PlanState.onTrack);
    });
  });

  group('next book', () {
    test('earlier nominations win ties', () {
      final ranked = rankNominations([
        nomination('late', votes: 5),
        nomination('early', votes: 4, voted: true, age: 9),
      ]);
      expect(ranked.first.id, 'early');
    });

    test('two votes per reader', () {
      final items = [
        nomination('a', voted: true),
        nomination('b', voted: true),
        nomination('c'),
      ];
      expect(voteProblem(items[2], items), isNotNull);
      expect(voteProblem(items[0], items), isNull, reason: 'taking it back');
    });

    test('current, past and repeated books cannot be nominated', () {
      expect(nominationProblem(book(), club(), const [], 'me'), isNotNull);
      final other = book(id: 'book_a');
      expect(nominationProblem(other, club(), const [], 'me'), isNull);
      expect(
        nominationProblem(other, club(past: ['book_a']), const [], 'me'),
        isNotNull,
      );
      expect(
        nominationProblem(other, club(), [nomination('a')], 'me'),
        isNotNull,
      );
      expect(
        nominationProblem(other, club(), [
          nomination('b', by: 'me'),
          nomination('c', by: 'me'),
        ], 'me'),
        isNotNull,
      );
    });
  });

  group('meetings', () {
    test('only real overlaps clash', () {
      final going = meeting('a', day(1, 19), going: true);
      expect(clashWith(meeting('b', day(1, 20)), [going])?.id, 'a');
      final after = meeting('c', going.endsAt);
      expect(clashWith(after, [going]), isNull);
      final cancelled = meeting('d', day(1, 19), going: true, cancelled: true);
      expect(clashWith(meeting('b', day(1, 19)), [cancelled]), isNull);
    });

    test('a running meeting is still upcoming', () {
      final running = meeting('a', now.subtract(const Duration(minutes: 30)));
      expect(upcoming([running], now), hasLength(1));
      expect(past([running], now), isEmpty);
      expect(countdown(running.startsAt, now), 'Now');
      expect(countdown(day(1, 1), now), 'Tomorrow');
    });
  });

  group('talk and activity', () {
    ReadingRoom room({List<Bond> bonds = const [], List<ClubPost>? posts}) =>
        ReadingRoom(
          meId: 'me',
          books: [book()],
          shelf: [entry()],
          clubs: [
            club(plan: [Milestone(150, day(-1)), Milestone(300, day(9))]),
          ],
          posts: posts ?? [post('1', 'x', 90), post('2', 'y', 250)],
          bonds: bonds,
        );

    test('own posts and read pages are never spoilers', () {
      expect(post('1', 'x', 101).isSpoilerFor('me', 100), isTrue);
      expect(post('1', 'x', 100).isSpoilerFor('me', 100), isFalse);
      expect(post('1', 'me', 200).isSpoilerFor('me', 100), isFalse);
    });

    test('muted and blocked readers vanish from the talk', () {
      final quiet = room(
        bonds: [Bond(memberId: 'x', kind: BondKind.mute, since: now)],
      );
      expect(quiet.talkOf(quiet.clubs.first).map((p) => p.id), ['2']);
    });

    test('activity never quotes a spoiler', () {
      final news = buildNews(
        room(
          posts: [
            post('q', 'me', 90),
            post('r', 'x', 250, parent: 'q'),
          ],
        ),
        now,
      );
      final reply = news.firstWhere((n) => n.kind == NewsKind.reply);
      expect(reply.text, isNot(contains('Secret')));
      expect(reply.text, contains('250'));
    });

    test('a missed plan step becomes a nudge', () {
      final nudge = buildNews(room(), now).single;
      expect(nudge.kind, NewsKind.behind);
      expect(nudge.text, startsWith('50 pages'));
    });
  });
}
