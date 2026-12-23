import 'package:threadly/domain/activity.dart';
import 'package:threadly/domain/ballot.dart';
import 'package:threadly/domain/habit.dart';
import 'package:threadly/domain/note.dart';
import 'package:threadly/domain/search.dart';
import 'package:threadly/domain/timeline.dart';
import 'package:threadly/domain/writer.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 5, 20, 12); // A Wednesday.

Note note(
  String id, {
  String author = 'ann',
  String body = 'Hello',
  String? to,
  String? quote,
  int minutesAgo = 0,
  int likes = 0,
  List<Mark> reposts = const [],
  List<Mark> likedBy = const [],
  ReplyRule rule = ReplyRule.everyone,
  Ballot? ballot,
}) => Note(
  id: id,
  authorId: author,
  body: body,
  postedAt: now.subtract(Duration(minutes: minutesAgo)),
  parentId: to,
  quoteId: quote,
  likes: likes,
  recentReposts: reposts,
  recentLikes: likedBy,
  replyRule: rule,
  ballot: ballot,
);

Writer writer(String id, {bool isFollowed = false, DateTime? followsMe}) =>
    Writer(
      id: id,
      name: id,
      handle: id,
      isFollowed: isFollowed,
      followsMeSince: followsMe,
    );

TimelineRules rules({
  List<Writer>? writers,
  Set<String> blocked = const {},
  Set<String> muted = const {},
  List<String> words = const [],
}) => TimelineRules(
  writers: writers ?? [writer('ann', isFollowed: true), writer('bo')],
  isBlocked: blocked.contains,
  isMuted: muted.contains,
  mutedWords: words,
);

void main() {
  test('character limit counts what people see', () {
    expect(canPublish('   '), isFalse);
    expect(canPublish('a' * 280), isTrue);
    expect(canPublish('a' * 281), isFalse);
    expect(remainingCharacters('👩‍👩‍👧'), 279);
  });

  group('editing', () {
    test('keeps every earlier wording', () {
      final once = note('1', author: me, body: 'A').edit('B', now);
      final twice = once.edit('C', now.add(const Duration(minutes: 5)));
      expect(twice.body, 'C');
      expect(twice.revisions.map((r) => r.body), ['A', 'B']);
      expect(once.edit(' B ', now), once, reason: 'nothing changed');
    });

    test('closes after 30 minutes and never applies to polls', () {
      expect(note('1', author: me, minutesAgo: 30).canEdit(now), isTrue);
      expect(note('1', author: me, minutesAgo: 31).canEdit(now), isFalse);
      expect(note('1').canEdit(now), isFalse);
      final poll = note(
        '1',
        author: me,
        ballot: Ballot(options: const [], closesAt: now),
      );
      expect(poll.canEdit(now), isFalse);
    });
  });

  test('reply rules', () {
    bool can(Note n, {Writer? author}) =>
        n.canReply(author: author, handle: 'alex');
    final following = note('1', rule: ReplyRule.following);
    expect(can(following, author: writer('ann')), isFalse);
    expect(can(following, author: writer('ann', followsMe: now)), isTrue);
    expect(can(note('1', rule: ReplyRule.mentioned)), isFalse);
    expect(
      can(note('1', rule: ReplyRule.mentioned, body: 'Ask @alex.')),
      isTrue,
    );
    expect(
      can(note('1', rule: ReplyRule.mentioned, body: 'Ask @alexa')),
      isFalse,
    );
    expect(can(note('1', author: me, rule: ReplyRule.mentioned)), isTrue);
  });

  group('polls', () {
    final ballot = Ballot(
      options: const [BallotOption('A', 3), BallotOption('B', 1)],
      closesAt: now,
    );
    final before = now.subtract(const Duration(minutes: 1));

    test('one vote, final, and only while open', () {
      final voted = ballot.vote(1, before);
      expect(voted.total, 5);
      expect(voted.share(1), 0.4);
      expect(voted.vote(0, before), voted);
      expect(ballot.vote(0, now), ballot, reason: 'closed at that moment');
      expect(ballot.vote(7, before), ballot);
    });

    test('results are hidden until they cannot sway a vote', () {
      expect(ballot.showsResults(before, isAuthor: false), isFalse);
      expect(ballot.showsResults(before, isAuthor: true), isTrue);
      expect(ballot.showsResults(now, isAuthor: false), isTrue);
    });

    test('needs two different options', () {
      expect(validateBallot(['a', '']), isNotNull);
      expect(validateBallot(['a', 'A']), isNotNull);
      expect(validateBallot(['a', 'b', '']), isNull);
    });
  });

  group('feeds', () {
    test('a repost brings a note in once, at the repost time', () {
      final feed = rules().following([
        note('1', minutesAgo: 60),
        note(
          '2',
          author: 'bo',
          minutesAgo: 500,
          reposts: [Mark(by: 'ann', at: now)],
        ),
        note('3', author: 'bo'),
        note('4', to: '1'),
        note('5', author: me, minutesAgo: 5),
      ]);
      expect(feed.map((e) => e.note.id), ['2', '5', '1']);
      expect(feed.first.repostedBy, 'ann');
    });

    test('blocks, mutes and muted words apply', () {
      final notes = [
        note('1', body: 'Free Playbook!'),
        note('2', body: 'Playbooks'),
        note('3', author: 'bo'),
      ];
      expect(
        rules(words: ['playbook']).ranked(notes, now).map((e) => e.note.id),
        unorderedEquals(['2', '3']),
      );
      expect(rules(muted: {'ann'}).ranked(notes, now), hasLength(1));
      expect(rules(blocked: {'bo'}).ranked(notes, now), hasLength(2));
    });

    test('ranking favours conversation and freshness', () {
      final ranked = rules(writers: const []).ranked([
        note('old', likes: 100, minutesAgo: 60 * 48),
        note('new', likes: 20, minutesAgo: 30),
        note('talked', likes: 20, minutesAgo: 30),
        note('r1', to: 'talked'),
      ], now);
      expect(ranked.map((e) => e.note.id), ['talked', 'new', 'old']);
    });
  });

  group('threads', () {
    final notes = [
      note('a', minutesAgo: 9),
      note('b', to: 'a', minutesAgo: 8),
      note('x', author: 'bo', to: 'a', minutesAgo: 7),
      note('c', to: 'b', minutesAgo: 6),
      note('d', to: 'x', minutesAgo: 5),
    ];

    test('unroll finds the whole run from any part', () {
      for (final id in ['a', 'b', 'c']) {
        final start = notes.firstWhere((n) => n.id == id);
        expect(unroll(notes, start).map((n) => n.id), ['a', 'b', 'c']);
      }
      expect(unroll(notes, notes.last).map((n) => n.id), ['d']);
    });

    test('ancestors, descendants and order of replies', () {
      expect(ancestorsOf(notes, notes.last).map((n) => n.id), ['a', 'x']);
      expect(threadIds(notes, 'x'), {'x', 'd'});
      final hidden = [
        for (final n in notes) n.id == 'b' ? n.copyWith(isHidden: true) : n,
      ];
      expect(repliesTo(notes, notes.first).first.id, 'b');
      expect(repliesTo(hidden, notes.first).last.id, 'b');
    });

    test('reading time is at least a minute', () {
      expect(readingMinutes([note('1')]), 1);
      expect(readingMinutes([note('1', body: 'word ' * 221)]), 2);
    });
  });

  test('search combines words, tags and authors', () {
    List<String> find(
      String query, {
      SearchScope scope = SearchScope.everyone,
    }) => searchNotes(
      [
        note('1', body: 'Docs first #Craft', likes: 1),
        note('2', author: 'bo', body: 'Docs last #craftwork', likes: 9),
      ],
      query,
      rules: rules(),
      handleOf: (id) => id,
      scope: scope,
    ).map((n) => n.id).toList();
    expect(find('docs'), ['2', '1']);
    expect(find('#craft docs'), ['1']);
    expect(find('from:@bo'), ['2']);
    expect(find('docs', scope: SearchScope.followed), ['1']);
  });

  test('activity covers every kind once', () {
    final items = buildActivity(
      notes: [
        note(
          '1',
          author: me,
          likedBy: [
            Mark(by: 'ann', at: now),
            Mark(by: 'bo', at: now),
          ],
          reposts: [Mark(by: 'ann', at: now)],
        ),
        note('2', to: '1', body: 'Also @alex'),
        note('3', quote: '1'),
        note('4', body: 'cc @alex'),
        note('5', author: 'bo', body: 'cc @alex'),
      ],
      writers: [writer('ann', followsMe: now)],
      handle: 'alex',
      rules: rules(blocked: {'bo'}),
    );
    expect(items, hasLength(6));
    expect(items.map((i) => i.kind).toSet(), ActivityKind.values.toSet());
    expect(items.firstWhere((i) => i.kind == ActivityKind.like).actorIds, [
      'ann',
    ]);
  });

  group('habit', () {
    Note mine(String id, int days) =>
        note(id, author: me, body: 'two words', minutesAgo: days * 1440);

    test('a streak survives until the end of today', () {
      expect(Habit.of([mine('1', 1), mine('2', 2)], now).streak, 2);
      expect(Habit.of([mine('1', 0), mine('2', 1)], now).streak, 2);
      expect(Habit.of([mine('1', 2)], now).streak, 0);
    });

    test('weeks start on Monday', () {
      final habit = Habit.of([mine('1', 2), mine('2', 3)], now);
      expect(habit.wordsThisWeek, 2);
      expect(habit.wordsLastWeek, 2);
      expect(habit.words[35], 2, reason: 'Monday of the current week');
      expect(habit.words[34], 2, reason: 'Sunday of last week');
    });
  });
}
