import 'package:pollster/domain/ballot.dart';
import 'package:pollster/domain/discover.dart';
import 'package:pollster/domain/insights.dart';
import 'package:pollster/domain/people.dart';
import 'package:pollster/domain/poll.dart';
import 'package:pollster/domain/poll_view.dart';
import 'package:pollster/domain/tally.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 6, 15, 12);

Poll poll({
  String id = 'p',
  PollType type = PollType.single,
  List<int> votes = const [3, 5],
  List<RankedBallot> ballots = const [],
  List<int> picks = const [],
  int maxPicks = 1,
  String author = 'x',
  Duration left = const Duration(days: 1),
  Duration age = const Duration(days: 2),
  Reveal reveal = Reveal.afterVote,
  DateTime? votedAt,
  int? guess,
  bool saved = false,
}) => Poll(
  id: id,
  category: PollCategory.food,
  question: 'Question $id',
  options: [
    for (final (i, v) in votes.indexed) PollOption('Option $i', [v, 0, 0, 0]),
  ],
  authorId: author,
  createdAt: now.subtract(age),
  endsAt: now.add(left),
  type: type,
  maxPicks: maxPicks,
  ballots: ballots,
  otherVoters: type == PollType.ranked
      ? ballots.fold(0, (s, b) => s + b.count)
      : votes.fold(0, (s, v) => s + v),
  myPicks: picks,
  votedAt: votedAt,
  reveal: reveal,
  myGuess: guess,
  saved: saved,
);

PollView view(
  List<Poll> polls, {
  List<PollComment> comments = const [],
  List<Bond> bonds = const [],
}) => PollView(
  meId: 'me',
  polls: polls,
  comments: comments,
  members: const [],
  bonds: bonds,
);

void main() {
  group('voting', () {
    test('own vote counts and shares follow', () {
      final voted = castVote(poll(votes: [1, 2]), [0], now);
      expect(voted.voters, 4);
      expect(voted.shareOf(0), 0.5);
      expect(voted.leader, isNull, reason: 'two against two is a tie');
    });

    test('invalid ballots leave the poll unchanged', () {
      final several = poll(type: PollType.multiple, maxPicks: 1);
      expect(castVote(several, [0, 1], now), several);
      expect(ballotProblem(several, [0, 0], now), isNotNull);
      expect(ballotProblem(several, [7], now), isNotNull);
      expect(ballotProblem(several, const [], now), isNotNull);
    });

    test('closed polls take no votes and no withdrawals', () {
      final closed = poll(left: Duration.zero, picks: [0]);
      expect(closed.isOpen(now), isFalse);
      expect(castVote(closed, [1], now), closed);
      expect(withdrawVote(closed, now), closed);
    });

    test('several-answer shares are per voter, not per pick', () {
      final p = Poll(
        id: 'm',
        category: PollCategory.food,
        question: 'Q',
        options: const [
          PollOption('A', [8, 0, 0, 0]),
          PollOption('B', [6, 0, 0, 0]),
        ],
        authorId: 'x',
        createdAt: now,
        endsAt: now.add(const Duration(days: 1)),
        type: PollType.multiple,
        maxPicks: 2,
        otherVoters: 10,
      );
      expect(p.shareOf(0) + p.shareOf(1), closeTo(1.4, 0.001));
    });
  });

  group('results', () {
    test('stay hidden until the vote or the close', () {
      expect(resultsVisible(poll(), now, 'me'), isFalse);
      expect(resultsVisible(poll(picks: [0]), now, 'me'), isTrue);
      final late = poll(picks: [0], reveal: Reveal.atClose);
      expect(resultsVisible(late, now, 'me'), isFalse);
      expect(resultsVisible(late, now, 'x'), isTrue, reason: 'author');
      expect(resultsVisible(poll(left: Duration.zero), now, 'me'), isTrue);
    });
  });

  group('runoff', () {
    test('a trailing first round can still win', () {
      final result = runoff(
        poll(
          type: PollType.ranked,
          votes: [0, 0, 0],
          ballots: const [
            RankedBallot([0, 1, 2], 40),
            RankedBallot([1, 0, 2], 35),
            RankedBallot([2, 1, 0], 25),
          ],
        ),
      );
      expect(result.rounds.first.eliminated, 2);
      expect(result.rounds.last.counts, {0: 40, 1: 60});
      expect(result.winner, 1);
    });

    test('a first-round majority ends it at once', () {
      final result = runoff(
        poll(
          type: PollType.ranked,
          votes: [0, 0, 0],
          ballots: const [
            RankedBallot([2], 6),
            RankedBallot([0], 5),
          ],
        ),
      );
      expect(result.rounds, hasLength(1));
      expect(result.winner, 2);
    });

    test('exhausted ballots shrink the majority', () {
      final result = runoff(
        poll(
          type: PollType.ranked,
          votes: [0, 0, 0],
          ballots: const [
            RankedBallot([0], 4),
            RankedBallot([1], 3),
            RankedBallot([2], 2),
          ],
        ),
      );
      expect(result.rounds.last.active, 7);
      expect(result.winner, 0);
    });

    test('a final tie has no winner', () {
      final result = runoff(
        poll(
          type: PollType.ranked,
          ballots: const [
            RankedBallot([0], 4),
            RankedBallot([1], 4),
          ],
        ),
      );
      expect(result.winner, isNull);
      expect(runoff(poll(type: PollType.ranked)).rounds, isEmpty);
    });
  });

  group('guessing', () {
    test('is over after the first vote, also when it is withdrawn', () {
      final fresh = poll(guess: 1);
      expect(canGuess(fresh, now, 'me'), isTrue);
      expect(canGuess(fresh, now, 'x'), isFalse, reason: 'own poll');
      final voted = castVote(fresh, [0], now);
      expect(voted.myGuess, 1);
      final back = withdrawVote(voted, now);
      expect(back.myGuess, isNull);
      expect(canGuess(back, now, 'me'), isFalse);
    });

    test('pays ten points per rival when right', () {
      final closed = poll(
        votes: [1, 9, 2],
        guess: 1,
        left: const Duration(hours: -1),
      );
      expect(guessResult(closed, now), GuessResult.right);
      expect(guessPoints(closed, now), 20);
      expect(guessResult(poll(guess: 1), now), GuessResult.pending);
      expect(guessPoints(poll(guess: 1), now), 0);
    });
  });

  group('authoring', () {
    test('content is fixed once somebody voted', () {
      expect(canEditContent(poll(votes: [0, 0]), now), isTrue);
      expect(canEditContent(poll(), now), isFalse);
    });

    test('extensions stop at thirty days in total', () {
      final p = poll(
        age: const Duration(days: 20),
        left: const Duration(days: 7),
      );
      expect(extendedEnd(p, 3, now), p.endsAt.add(const Duration(days: 3)));
      expect(extendedEnd(p, 4, now), isNull);
      expect(extendedEnd(poll(left: Duration.zero), 1, now), isNull);
    });

    test('answers must be two or more and distinct', () {
      expect(optionsProblem(['A', ' ']), isNotNull);
      expect(optionsProblem(['Tea', 'tea ']), isNotNull);
      expect(optionsProblem(['Tea', 'Coffee', '']), isNull);
    });
  });

  group('discovery', () {
    test('trending weighs votes against age, closed polls go last', () {
      final sorted = sortPolls(
        [
          poll(id: 'closed', votes: [900, 0], left: const Duration(hours: -1)),
          poll(id: 'old', votes: [100, 0], age: const Duration(days: 20)),
          poll(id: 'new', votes: [60, 0], age: const Duration(hours: 2)),
        ],
        PollSort.trending,
        now,
      );
      expect(sorted.map((p) => p.id), ['new', 'old', 'closed']);
    });

    test('search looks at answers too', () {
      expect(const PollQuery(text: 'option 1').matches(poll(), now), isTrue);
      expect(const PollQuery(text: 'zebra').matches(poll(), now), isFalse);
      expect(
        const PollQuery(unvotedOnly: true).matches(poll(picks: [0]), now),
        isFalse,
      );
    });
  });

  group('insights', () {
    test('streak survives until the end of today', () {
      final days = {DateTime(2026, 6, 14), DateTime(2026, 6, 13)};
      expect(voteStreak(days, now), 2);
      expect(voteStreak({...days, DateTime(2026, 6, 15)}, now), 3);
      expect(voteStreak({DateTime(2026, 6, 13)}, now), 0);
      expect(
        voteStreak({
          DateTime(2026, 3),
          DateTime(2026, 2, 28),
        }, DateTime(2026, 3)),
        2,
      );
    });

    test('hidden results never leak into the comparison', () {
      final profile = voterProfile(
        [
          poll(id: 'a', picks: [1], votedAt: now),
          poll(id: 'b', picks: [0], votedAt: now),
          poll(id: 'c', picks: [1], votedAt: now, reveal: Reveal.atClose),
        ],
        now,
        'me',
      );
      expect(profile.votes, 3);
      expect(profile.decided, 2);
      expect(profile.withMajority, 1);
      expect(profile.boldest?.id, 'b');
    });
  });

  group('activity', () {
    test('tells about results, closing polls and comments', () {
      final news = buildNews(
        view(
          [
            poll(id: 'done', picks: [0], left: const Duration(hours: -3)),
            poll(id: 'soon', saved: true, left: const Duration(hours: 5)),
            poll(id: 'mine', author: 'me', votes: [0, 0]),
          ],
          comments: [
            PollComment(
              id: 'c',
              pollId: 'mine',
              authorId: 'x',
              body: 'Hi',
              createdAt: now,
            ),
          ],
        ),
        now,
      );
      expect(news.map((n) => n.kind).toSet(), {
        NewsKind.closed,
        NewsKind.endingSoon,
        NewsKind.comment,
      });
    });

    test('muted authors stay silent', () {
      final muted = view(
        [
          poll(picks: [0], left: const Duration(hours: -3)),
        ],
        bonds: [Bond(memberId: 'x', kind: BondKind.mute, since: now)],
      );
      expect(buildNews(muted, now), isEmpty);
      expect(muted.visiblePolls, isEmpty);
    });
  });

  test('shared text hides numbers until they are public', () {
    final p = poll(votes: [1, 3]);
    expect(shareText(p, showResults: true), contains('75%  Option 1'));
    expect(shareText(p, showResults: false), isNot(contains('%')));
  });
}
