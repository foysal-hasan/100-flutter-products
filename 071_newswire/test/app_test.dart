import 'package:newswire/app.dart';
import 'package:newswire/data/article_mapper.dart';
import 'package:newswire/data/mock_seed.dart';
import 'package:newswire/domain/alerts.dart';
import 'package:newswire/domain/archive_query.dart';
import 'package:newswire/domain/article.dart';
import 'package:newswire/domain/briefing.dart';
import 'package:newswire/domain/comment.dart';
import 'package:newswire/domain/follow.dart';
import 'package:newswire/domain/library.dart';
import 'package:newswire/domain/reading.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 3, 30, 9);

Article story(
  String id, {
  NewsCategory category = NewsCategory.world,
  int hoursAgo = 1,
  String author = 'Ann',
  List<String> topics = const [],
  bool breaking = false,
  int words = 100,
}) => Article(
  id: id,
  headline: 'Headline $id',
  summary: 'Summary',
  paragraphs: [List.filled(words, 'word').join(' ')],
  author: author,
  category: category,
  topics: topics,
  isBreaking: breaking,
  publishedAt: now.subtract(Duration(hours: hoursAgo)),
);

void main() {
  smokeTest(
    name: 'newswire',
    seed: mockSeed,
    app: (s) => NewswireApp(services: s),
  );

  final articles = mockSeed['articles']!.map(articleFromJson).toList();

  test('edition filters by category and sorts newest first', () {
    final sport = edition(articles, category: NewsCategory.sport);
    expect(sport.map((a) => a.id), ['a6', 'a23', 'a12', 'a24']);
  });

  test('blank queries match nothing and matching ignores case', () {
    expect(articles.first.matches('  '), isFalse);
    expect(articles.first.matches('VELMORA'), isTrue);
    expect(articles.first.readingMinutes, greaterThanOrEqualTo(1));
  });

  test('every seeded reference points to an existing record', () {
    final ids = {for (final a in articles) a.id};
    final reporters = {for (final r in mockSeed['reporters']!) r['id']};
    expect(
      articles.map((a) => a.author).toSet().difference(reporters),
      isEmpty,
    );
    for (final c in ['readings', 'highlights', 'comments', 'liveStories']) {
      for (final record in mockSeed[c]!) {
        expect(
          ids,
          contains(record['articleId']),
          reason: '$c ${record['id']}',
        );
      }
    }
  });

  group('reading log', () {
    final a = story('a', words: 1000);
    Reading read(int daysAgo, double progress, {String id = 'a'}) =>
        Reading.today(
          id,
          progress,
          now: DateTime(now.year, now.month, now.day - daysAgo, 8),
        );

    test('rereading adds no minutes and resuming adds the rest', () {
      final log = ReadingLog(
        [read(0, 1), read(1, .4), read(2, .4)],
        [a],
        now: now,
      );
      final length = a.readingMinutes;
      expect(log.minutesOn(DateTime(2026, 3, 28)), closeTo(length * .4, .001));
      expect(log.minutesOn(DateTime(2026, 3, 29)), 0);
      expect(log.minutesOn(now), closeTo(length * .6, .001));
      expect(log.isRead('a'), isTrue);
    });

    test('streak survives until the end of the next day', () {
      expect(ReadingLog([read(1, 1), read(2, 1)], [a], now: now).streak, 2);
      expect(ReadingLog([read(2, 1), read(3, 1)], [a], now: now).streak, 0);
      expect(ReadingLog(const [], [a], now: now).streak, 0);
    });

    test('unfinished excludes articles finished on another day', () {
      final log = ReadingLog(
        [read(0, .3), read(3, 1), read(0, .5, id: 'b')],
        [a, story('b')],
        now: now,
      );
      expect(log.unfinished.map((x) => x.id), ['b']);
      expect(log.blindSpots, isNot(contains(NewsCategory.world)));
    });
  });

  test('recommendations rank follows, push read down and hide muted', () {
    final interests = Interests(const [
      Follow(FollowKind.reporter, 'Bea'),
      Follow(FollowKind.section, 'world'),
      Follow(FollowKind.muted, 'Football'),
    ]);
    final feed = [
      story('section'),
      story('reporter', author: 'Bea', category: NewsCategory.sport),
      story('muted', author: 'Bea', topics: ['Football']),
      story('unrelated', category: NewsCategory.culture),
      story('read', author: 'Bea'),
    ];
    final log = ReadingLog(
      [Reading.today('read', 1, now: now)],
      feed,
      now: now,
    );
    expect(interests.recommend(feed, log, now: now).map((a) => a.id), [
      'reporter',
      'section',
      'read',
    ]);
    expect(interests.reasonFor(feed[1]), 'You follow Bea');
  });

  test('briefing opens with breaking news and spreads across sections', () {
    final picks = dailyBriefing(
      [
        story('w1'),
        story('w2', hoursAgo: 2),
        story('s1', category: NewsCategory.sport, hoursAgo: 5),
        story('b', category: NewsCategory.science, hoursAgo: 9, breaking: true),
        story('old', category: NewsCategory.culture, hoursAgo: 60),
      ],
      Interests(const []),
      size: 4,
      now: now,
    );
    expect(picks.map((a) => a.id), ['b', 'w1', 's1', 'w2']);
  });

  test('fitInto never exceeds the available time', () {
    final candidates = [
      story('long', words: 700),
      story('mid', words: 350),
      story('short', words: 20),
    ];
    final picks = fitInto(5, candidates);
    expect(picks.map((a) => a.id), ['long', 'short']);
    expect(picks.fold<int>(0, (s, a) => s + a.readingMinutes), lessThan(6));
    expect(fitInto(0, candidates), isEmpty);
  });

  test('archive search ranks headline hits first and applies filters', () {
    bool unread(String id) => false;
    const query = ArchiveQuery(text: 'reef');
    final all = query.run(articles, isRead: unread, now: DateTime.now());
    expect(all.first.id, 'a2');
    final none = query
        .copyWith(sections: {NewsCategory.sport})
        .run(articles, isRead: unread, now: DateTime.now());
    expect(none, isEmpty);
    expect(query.copyWith(period: Period.day).filterCount, 1);
    expect(
      const ArchiveQuery(
        unreadOnly: true,
      ).run(articles, isRead: (_) => true, now: DateTime.now()),
      isEmpty,
    );
  });

  group('comments', () {
    Comment comment(String id, {String? parent, int likes = 0, int min = 0}) =>
        Comment(
          id: id,
          articleId: 'a',
          authorId: id == 'mine' ? 'me' : 'other',
          author: id,
          at: now.subtract(Duration(minutes: min)),
          body: 'text',
          likes: likes,
          parentId: parent,
        );

    test('validation rejects links, shouting and short text', () {
      expect(Comment.validate('hi'), isNotNull);
      expect(Comment.validate('see https://spam.example'), isNotNull);
      expect(Comment.validate('THIS IS SHOUTING LOUDLY'), isNotNull);
      expect(Comment.validate('A fair point about trams.'), isNull);
    });

    test('only the author can edit, and only for fifteen minutes', () {
      expect(comment('mine', min: 15).canEdit('me', now), isTrue);
      expect(comment('mine', min: 16).canEdit('me', now), isFalse);
      expect(comment('x').canEdit('me', now), isFalse);
      expect(Comment.isOpen(story('a', hoursAgo: 71), now), isTrue);
      expect(Comment.isOpen(story('a', hoursAgo: 72), now), isFalse);
    });

    test('threads keep replies with parents and rescue orphans', () {
      final thread = threadOf(
        [
          comment('a', likes: 1),
          comment('b', likes: 9),
          comment('r', parent: 'a', likes: 99),
          comment('orphan', parent: 'gone', likes: 5),
        ],
        'a',
        CommentSort.top,
      );
      expect(thread.map((c) => c.id), ['b', 'orphan', 'a', 'r']);
    });
  });

  test('an article raises one alert, for the strongest reason', () {
    List<NewsAlert> build(Set<AlertKind> enabled) => buildAlerts(
      articles: [
        story('x', author: 'Bea', breaking: true),
        story('y', hoursAgo: 200, breaking: true),
      ],
      live: const [],
      comments: const [],
      keywords: const [KeywordAlert(id: 'k', phrase: 'headline')],
      interests: Interests(const [Follow(FollowKind.reporter, 'Bea')]),
      enabled: enabled,
      userId: 'me',
      now: now,
    );
    expect(build(AlertKind.values.toSet()).single.kind, AlertKind.breaking);
    expect(build({AlertKind.reporter}).single.kind, AlertKind.reporter);
    expect(build({}), isEmpty);
  });

  test('list names are unique, ignoring case, except for the edited list', () {
    final lists = [
      ReadingList(
        id: '1',
        name: 'Weekend',
        articleIds: const [],
        createdAt: now,
      ),
    ];
    expect(ReadingList.validateName('weekend ', lists), isNotNull);
    expect(ReadingList.validateName('weekend', lists, editingId: '1'), isNull);
    expect(lists.first.toggle('a').toggle('a').articleIds, isEmpty);
  });

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('reader opens an article, saves it and comments', (tester) async {
    await pumpTestApp(
      tester,
      name: 'newswire',
      seed: {
        for (final key in mockSeed.keys) key: const [],
        'articles': [
          {...mockSeed['articles']!.firstWhere((a) => a['id'] == 'a2')},
        ],
      },
      app: (s) => NewswireApp(services: s),
    );
    await tester.tap(find.textContaining('Deep-sea survey').first);
    await settle(tester);
    expect(find.byTooltip('Text size'), findsOneWidget);
    await tester.tap(find.byTooltip('Save article').last);
    await settle(tester);
    expect(find.byTooltip('Remove bookmark'), findsWidgets);

    await tester.open(find.text('Discussion (0)'));
    await tester.open(find.text('Write a comment'));
    await tester.tap(find.text('Post'));
    await settle(tester);
    expect(find.text('Write a little more'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'What a find!');
    await tester.tap(find.text('Post'));
    await settle(tester);
    expect(find.text('What a find!'), findsOneWidget);
    expect(find.text(DemoAccount.name), findsOneWidget);
    await close(tester);
  });

  testWidgets('deleting a reading list can be undone', (tester) async {
    await pumpTestApp(
      tester,
      name: 'newswire',
      seed: mockSeed,
      app: (s) => NewswireApp(services: s),
    );
    await tester.tap(find.text('Library'));
    await settle(tester);
    await tester.tap(find.text('Weekend reads'));
    await settle(tester);
    await tester.tap(find.byTooltip('Delete list'));
    await settle(tester);
    expect(find.text('Weekend reads'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Weekend reads'), findsOneWidget);
    await close(tester);
  });

  testWidgets('muting a topic removes it from For you', (tester) async {
    await pumpTestApp(
      tester,
      name: 'newswire',
      seed: mockSeed,
      app: (s) => NewswireApp(services: s),
    );
    await tester.tap(find.text('For you'));
    await settle(tester);
    expect(find.textContaining('Because you follow Oceans'), findsWidgets);
    await tester.tap(find.widgetWithText(ActionChip, 'Oceans'));
    await settle(tester);
    await tester.tap(find.byTooltip('Mute topic'));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.textContaining('Because you follow Oceans'), findsNothing);
    await close(tester);
  });
}
