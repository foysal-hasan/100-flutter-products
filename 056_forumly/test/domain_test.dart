import 'package:forumly/domain/feed.dart';
import 'package:forumly/domain/forum.dart';
import 'package:forumly/domain/forum_view.dart';
import 'package:forumly/domain/inbox.dart';
import 'package:forumly/domain/karma.dart';
import 'package:forumly/domain/moderation.dart';
import 'package:forumly/domain/people.dart';
import 'package:forumly/domain/rules.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 6, 15, 12);

ForumThread thread(
  String id, {
  String author = 'a',
  String community = 'c',
  String title = 'A title',
  int score = 0,
  int vote = 0,
  Duration age = const Duration(hours: 1),
  bool pinned = false,
  bool locked = false,
  Flair flair = Flair.discussion,
  String? answer,
}) => ForumThread(
  id: id,
  communityId: community,
  title: title,
  body: 'Body',
  authorId: author,
  createdAt: now.subtract(age),
  baseScore: score,
  vote: vote,
  pinned: pinned,
  locked: locked,
  flair: flair,
  answerId: answer,
);

Reply reply(
  String id, {
  String thread = 't',
  String? parent,
  String author = 'a',
  int score = 0,
  String body = 'Text',
}) => Reply(
  id: id,
  threadId: thread,
  parentId: parent,
  authorId: author,
  body: body,
  createdAt: now.subtract(const Duration(minutes: 30)),
  baseScore: score,
);

Community community({String id = 'c', List<String> mods = const ['me']}) =>
    Community(
      id: id,
      name: 'Balcony Growers',
      about: '',
      icon: CommunityIcon.garden,
      color: Colors.green,
      moderatorIds: mods,
      createdAt: now,
      joined: true,
    );

Report report(String id, String target, String by, {String? community = 'c'}) =>
    Report(
      id: id,
      target: ReportTarget.thread,
      targetId: target,
      reporterId: by,
      communityId: community,
      reason: ReportReason.spam,
      createdAt: now,
    );

Bond bond(String member, BondKind kind) => Bond(
  memberId: member,
  kind: kind,
  since: now.subtract(const Duration(days: 2)),
);

ForumView view({
  List<ForumThread> threads = const [],
  List<Reply> replies = const [],
  List<Bond> bonds = const [],
  List<Report> reports = const [],
}) => ForumView(
  meId: 'me',
  communities: [community()],
  threads: threads,
  replies: replies,
  members: const [],
  bonds: bonds,
  reports: reports,
);

void main() {
  group('feed', () {
    test('pinned threads lead, then the chosen order applies', () {
      final sorted = sortThreads(
        [thread('a', score: 9), thread('b', score: 1, pinned: true)],
        ThreadSort.top,
        now,
        pinnedFirst: true,
      );
      expect(sorted.map((t) => t.id), ['b', 'a']);
    });

    test('hot prefers a fresh thread over an old one with more votes', () {
      final sorted = sortThreads(
        [
          thread('old', score: 300, age: const Duration(days: 5)),
          thread('new', score: 40),
        ],
        ThreadSort.hot,
        now,
      );
      expect(sorted.first.id, 'new');
    });

    test('query needs every word and respects the period', () {
      final t = thread(
        'a',
        title: 'Basil on a sill',
        age: const Duration(days: 8),
      );
      expect(const ThreadQuery(text: 'sill basil').matches(t, now), isTrue);
      expect(const ThreadQuery(text: 'basil mint').matches(t, now), isFalse);
      expect(const ThreadQuery(period: Period.week).matches(t, now), isFalse);
      expect(const ThreadQuery(period: Period.month).matches(t, now), isTrue);
    });

    test('unanswered filter keeps open questions only', () {
      const query = ThreadQuery(unansweredOnly: true);
      expect(query.matches(thread('a', flair: Flair.question), now), isTrue);
      expect(
        query.matches(thread('a', flair: Flair.question, answer: 'r'), now),
        isFalse,
      );
      expect(query.matches(thread('a'), now), isFalse);
    });

    test('accepted answer leads and collapsed branches are counted', () {
      final replies = [
        reply('a', score: 50),
        reply('b', score: 1),
        reply('a1', parent: 'a'),
        reply('a2', parent: 'a1'),
      ];
      final nodes = flattenReplies(replies, answerId: 'b', collapsed: {'a'});
      expect(nodes.map((n) => n.reply.id), ['b', 'a']);
      expect(nodes.last.hiddenChildren, 2);
    });
  });

  group('rules', () {
    test('threads archive after 180 days', () {
      expect(
        replyProblem(thread('a', age: const Duration(days: 179)), now),
        isNull,
      );
      expect(
        replyProblem(thread('a', age: const Duration(days: 180)), now),
        contains('Archived'),
      );
      expect(replyProblem(thread('a', locked: true), now), contains('locked'));
    });

    test('edits in the first five minutes leave no mark', () {
      expect(editMark(now.subtract(const Duration(minutes: 4)), now), isNull);
      expect(editMark(now.subtract(const Duration(minutes: 5)), now), now);
    });

    test('community names are unique ignoring case and spaces', () {
      final existing = [community()];
      expect(communityNameProblem('balconygrowers', existing), isNotNull);
      expect(
        communityNameProblem('Balcony Growers', existing, editingId: 'c'),
        isNull,
      );
      expect(communityNameProblem('ab', existing), isNotNull);
    });

    test('similar threads need two shared words', () {
      final threads = [
        thread('a', title: 'Yellow leaves on basil'),
        thread('b', title: 'Yellow raincoats'),
      ];
      expect(
        similarThreads(
          'Why are my basil leaves pale',
          threads,
        ).map((t) => t.id),
        ['a'],
      );
      expect(similarThreads('', threads), isEmpty);
    });

    test('an owner cannot leave, other moderators can', () {
      final c = community(mods: ['me', 'x']);
      expect(c.canLeave('me'), isFalse);
      expect(c.canLeave('x'), isTrue);
    });
  });

  group('moderation', () {
    test('queue covers own communities and puts urgent cases first', () {
      final queue = moderationQueue(
        [
          report('1', 'a', 'x'),
          report('2', 'b', 'x'),
          report('3', 'b', 'y'),
          report('4', 'b', 'z'),
          report('5', 'q', 'x', community: 'other'),
        ],
        [community()],
        'me',
      );
      expect(queue.map((c) => c.first.targetId), ['b', 'a']);
      expect(queue.first.isUrgent, isTrue);
      expect(queue.last.isUrgent, isFalse);
    });

    test('only two threads can be pinned', () {
      final threads = [thread('a', pinned: true), thread('b', pinned: true)];
      expect(pinProblem(thread('c'), threads), isNotNull);
      expect(pinProblem(thread('c'), threads.take(1)), isNull);
    });
  });

  group('visibility', () {
    test('blocked, muted and reported content leaves the feed', () {
      final forum = view(
        threads: [
          thread('1', author: 'blocked'),
          thread('2', author: 'muted'),
          thread('3', author: 'ok'),
          thread('4', author: 'ok'),
        ],
        bonds: [bond('blocked', BondKind.block), bond('muted', BondKind.mute)],
        reports: [report('r', '3', 'me')],
      );
      expect(forum.visibleThreads.map((t) => t.id), ['4']);
    });

    test('a dismissed report brings the post back', () {
      final forum = view(
        threads: [thread('3')],
        reports: [report('r', '3', 'me').resolve(ReportStatus.dismissed, now)],
      );
      expect(forum.visibleThreads, hasLength(1));
    });
  });

  group('inbox', () {
    test('collects replies, mentions and followed posts, newest first', () {
      final inbox = buildInbox(
        view(
          threads: [
            thread('mine', author: 'me', age: const Duration(days: 3)),
            thread('other', author: 'friend'),
          ],
          replies: [
            reply('1', thread: 'mine', author: 'x'),
            reply('2', thread: 'other', author: 'x', body: 'Ask @alexmorgan'),
            reply('3', thread: 'other', author: 'me'),
          ],
          bonds: [bond('friend', BondKind.follow)],
        ),
        myHandle: 'alexmorgan',
      );
      expect(inbox.map((i) => i.kind).toSet(), {
        InboxKind.threadReply,
        InboxKind.mention,
        InboxKind.followedPost,
      });
      expect(inbox.last.kind, InboxKind.followedPost);
    });

    test('badge ignores read, old and followed-post items', () {
      InboxItem item(InboxKind kind, int days) => InboxItem(
        id: 'x',
        kind: kind,
        at: now.subtract(Duration(days: days)),
        preview: '',
      );
      expect(item(InboxKind.mention, 1).isPending({}, now), isTrue);
      expect(item(InboxKind.mention, 1).isPending({'x'}, now), isFalse);
      expect(item(InboxKind.mention, 7).isPending({}, now), isFalse);
      expect(item(InboxKind.followedPost, 1).isPending({}, now), isFalse);
    });

    test('muted members never notify', () {
      final inbox = buildInbox(
        view(
          threads: [thread('mine', author: 'me')],
          replies: [reply('1', thread: 'mine', author: 'x')],
          bonds: [bond('x', BondKind.mute)],
        ),
        myHandle: 'me',
      );
      expect(inbox, isEmpty);
    });
  });

  group('karma', () {
    test('own votes do not count and accepted answers add a bonus', () {
      final result = karmaReport(
        userId: 'me',
        viewerId: 'me',
        threads: [
          thread('a', author: 'me', score: 10, vote: 1),
          thread('b', author: 'x', answer: 'r'),
        ],
        replies: [reply('r', thread: 'b', author: 'me', score: 5)],
        now: now,
      );
      expect(result.total, 10 + 5 + answerBonus);
      expect(result.acceptedAnswers, 1);
      expect(result.weekly.last, 2);
    });

    test('accepting your own reply earns nothing extra', () {
      final result = karmaReport(
        userId: 'me',
        viewerId: 'me',
        threads: [thread('a', author: 'me', answer: 'r')],
        replies: [reply('r', thread: 'a', author: 'me')],
        now: now,
      );
      expect(result.total, 0);
    });

    test('ranks change at their thresholds', () {
      expect(Rank.of(99), Rank.newcomer);
      expect(Rank.of(100), Rank.regular);
      expect(Rank.of(-4), Rank.newcomer);
      expect(Rank.legend.next, isNull);
      expect(Rank.regular.progress(300), 0.5);
    });
  });

  test('blocking replaces a follow', () {
    expect(bondsReplacedBy(BondKind.block), contains(BondKind.follow));
    expect(bondsReplacedBy(BondKind.follow), contains(BondKind.block));
  });
}
