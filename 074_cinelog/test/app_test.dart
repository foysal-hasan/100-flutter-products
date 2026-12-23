import 'dart:math';

import 'package:cinelog/app.dart';
import 'package:cinelog/data/mappers.dart';
import 'package:cinelog/data/mock_seed.dart';
import 'package:cinelog/domain/badges.dart';
import 'package:cinelog/domain/community.dart';
import 'package:cinelog/domain/film.dart';
import 'package:cinelog/domain/film_list.dart';
import 'package:cinelog/domain/film_query.dart';
import 'package:cinelog/domain/stats.dart';
import 'package:cinelog/domain/tonight.dart';
import 'package:cinelog/domain/viewing.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 7, 2, 12);

Film film(
  String id, {
  Genre genre = Genre.drama,
  int minutes = 100,
  int? waited,
  int releasedDaysAgo = 400,
  String director = 'D',
  List<String> services = const [],
}) => Film(
  id: id,
  title: id,
  director: director,
  releasedOn: DateTime(now.year, now.month, now.day - releasedDaysAgo),
  minutes: minutes,
  genre: genre,
  synopsis: '',
  services: services,
  watchlistedAt: waited == null ? null : now.subtract(Duration(days: waited)),
);

Viewing viewing(
  String film,
  int daysAgo, {
  double stars = 4,
  Venue venue = Venue.home,
}) => Viewing(
  id: '$film$daysAgo',
  filmId: film,
  on: DateTime(now.year, now.month, now.day - daysAgo),
  stars: stars,
  venue: venue,
);

void main() {
  smokeTest(
    name: 'cinelog',
    seed: mockSeed,
    app: (s) => CinelogApp(services: s),
  );

  final films = mockSeed['films']!.map(filmFromJson).toList();

  test('seeded records refer to existing films and members', () {
    final ids = {for (final f in films) f.id};
    final members = {for (final m in mockSeed['members']!) m['id']};
    for (final v in [...mockSeed['viewings']!, ...mockSeed['reviews']!]) {
      expect(ids, contains(v['filmId']));
    }
    for (final r in mockSeed['reviews']!) {
      expect(members, contains(r['memberId']));
    }
    for (final v in mockSeed['viewings']!.map(viewingFromJson)) {
      final watched = films.firstWhere((f) => f.id == v.filmId);
      expect(watched.isReleased(v.on), isTrue, reason: watched.title);
    }
  });

  group('diary', () {
    test('ratings snap to half stars and tags are cleaned', () {
      expect(Viewing.snap(3.3), 3.5);
      expect(Viewing.snap(0), .5);
      expect(Viewing.snap(9), 5);
      expect(Viewing.parseTags(' Cosy, rain ,cosy,,'), ['cosy', 'rain']);
    });

    test('the first viewing is not a rewatch and the latest rating counts', () {
      final diary = Diary([
        viewing('a', 30, stars: 3),
        viewing('a', 1, stars: 5),
        viewing('b', 2),
      ]);
      expect(diary.isRewatch(diary.of('a').first), isTrue);
      expect(diary.isRewatch(diary.of('a').last), isFalse);
      expect(diary.starsFor('a'), 5);
      expect(diary.starsFor('zzz'), isNull);
    });
  });

  group('stats', () {
    test('aggregate entries and ignore removed films', () {
      final stats = FilmStats(
        [
          viewing('a', 1, stars: 5),
          viewing('a', 40, stars: 4),
          viewing('b', 2, stars: .5),
          viewing('gone', 3),
        ],
        [film('a', director: 'X'), film('b', director: 'Y', minutes: 90)],
      );
      expect(stats.minutes, 290);
      expect(stats.averageFor(Genre.drama), closeTo(3.17, .01));
      expect(stats.byStars.first, 1);
      expect(stats.byStars.last, 1);
      expect(stats.topDirectors.first, ('X', 2, 4.5));
      expect(FilmStats(const [], const []).averageStars, 0);
    });

    test('the yearly goal compares with an even pace', () {
      YearGoal goal(int watched, DateTime on) =>
          YearGoal(target: 24, watched: watched, on: on);
      expect(goal(12, now).ahead, 0);
      expect(goal(14, now).summary, '2 ahead of pace');
      expect(goal(9, now).summary, '3 behind pace');
      expect(goal(24, now).summary, 'Goal reached');
      expect(goal(0, DateTime(2026)).ahead, 0);
      expect(goal(23, DateTime(2028, 12, 31)).ahead, -1);
    });
  });

  test('taste match needs three shared films', () {
    MemberReview review(String film, double stars) => MemberReview(
      id: film,
      memberId: 'm',
      filmId: film,
      stars: stars,
      at: now,
    );
    final diary = Diary([
      viewing('a', 1),
      viewing('b', 2),
      viewing('c', 3, stars: 5),
    ]);
    expect(tasteMatch(diary, [review('a', 4), review('b', 4)], 'm'), isNull);
    final alike = [review('a', 4), review('b', 4), review('c', 5)];
    expect(tasteMatch(diary, alike, 'm'), 1);
    final opposite = [review('a', .5), review('b', .5), review('c', .5)];
    expect(tasteMatch(diary, opposite, 'm'), 0);
  });

  group('tonight', () {
    final pool = [
      film('new', waited: 1),
      film('old', waited: 90),
      film('long', waited: 20, minutes: 180),
      film('unreleased', waited: 5, releasedDaysAgo: -3),
      film('unlisted'),
      film('stream', waited: 10, services: ['Lantern']),
    ];

    test('offers only released films that fit, longest waiting first', () {
      final fits = const TonightFilter(
        maxMinutes: 120,
      ).candidates(pool, services: const {}, now: now);
      expect(fits.map((f) => f.id), ['old', 'stream', 'new']);
      final mine = const TonightFilter(
        myServicesOnly: true,
      ).candidates(pool, services: const {'Lantern'}, now: now);
      expect(mine.single.id, 'stream');
    });

    test('favours films that waited longer and avoids repeats', () {
      final pair = [pool[1], pool[0]];
      final random = Random(7);
      final counts = <String, int>{};
      for (var i = 0; i < 600; i++) {
        final id = pickTonight(pair, random)!.id;
        counts[id] = (counts[id] ?? 0) + 1;
      }
      expect(counts['old'], greaterThan(counts['new']! * 1.5));
      expect(pickTonight(pair, random, except: pair.first), pair.last);
      expect(pickTonight([pair.first], random, except: pair.first), pair.first);
      expect(pickTonight(const [], random), isNull);
    });
  });

  test('activity announces openings and friends on relevant films', () {
    final list = [
      film('soon', waited: 1, releasedDaysAgo: -5),
      film('far', waited: 1, releasedDaysAgo: -40),
      film('out', waited: 1, releasedDaysAgo: 2),
      film('seen'),
      film('other'),
    ];
    MemberReview by(String member, String film) => MemberReview(
      id: '$member$film',
      memberId: member,
      filmId: film,
      stars: 3,
      at: now.subtract(const Duration(days: 1)),
    );
    final items = buildActivity(
      films: list,
      diary: Diary([viewing('seen', 3)]),
      members: const [
        Member(id: 'f', name: 'Fay', bio: '', isFollowed: true),
        Member(id: 's', name: 'Sam', bio: ''),
      ],
      reviews: [by('f', 'seen'), by('f', 'other'), by('s', 'seen')],
      now: now,
    );
    expect(items.map((a) => (a.kind, a.filmId)), [
      (ActivityKind.comingSoon, 'soon'),
      (ActivityKind.sameFilm, 'seen'),
      (ActivityKind.outNow, 'out'),
    ]);
  });

  test('queries combine filters and never show unreleased films', () {
    final diary = Diary([viewing('f1', 1)]);
    List<Film> run(FilmQuery q) => q.run(
      films,
      diary: diary,
      services: const {'Lantern'},
      now: DateTime.now(),
    );
    expect(run(const FilmQuery()), hasLength(26));
    expect(run(const FilmQuery(text: 'noor vega')), isNotEmpty);
    expect(run(const FilmQuery(seen: SeenFilter.seen)).single.id, 'f1');
    expect(
      run(const FilmQuery(onMyServices: true, genre: Genre.sciFi)),
      isEmpty,
    );
    expect(run(const FilmQuery(sort: FilmSort.shortest)).first.minutes, 84);
  });

  test('badges measure progress towards their rule', () {
    final badges = {
      for (final b in computeBadges(
        Diary([
          viewing('a', 1, venue: Venue.cinema),
          viewing('b', 1),
          viewing('c', 9),
        ]),
        [
          film('a'),
          film('b'),
          film('c', genre: Genre.comedy),
          film('next', releasedDaysAgo: -9),
        ],
        now: now,
      ))
        b.name: b,
    };
    expect(badges['Double feature']!.isEarned, isTrue);
    expect(badges['Completionist']!.isEarned, isTrue);
    expect(badges['Genre hopper']!.current, 2);
    expect(badges['Big screen']!.progress, .1);
  });

  test('lists toggle, move and report progress', () {
    const list = FilmList(id: 'l', name: 'L', filmIds: ['a', 'b', 'c']);
    expect(list.moved(0, 2).filmIds, ['b', 'c', 'a']);
    expect(list.toggled('b').filmIds, ['a', 'c']);
    expect(list.progress(Diary([viewing('a', 1)])), closeTo(.333, .001));
    expect(const FilmList(id: 'e', name: '').progress(Diary(const [])), 0);
  });

  Future<void> launch(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(780, 1688)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await pumpTestApp(
      tester,
      name: 'cinelog',
      seed: mockSeed,
      app: (s) => CinelogApp(services: s),
    );
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('logging a film saves an entry and clears the watchlist', (
    tester,
  ) async {
    await launch(tester);
    await tester.tab(2);
    await tester.open(find.text('Quiet Frequency'));
    await tester.open(find.text('Log this film'));
    expect(find.text('Choose a rating'), findsOneWidget);
    final stars = find.byKey(const ValueKey('star_input'));
    await tester.tapAt(
      tester.getTopLeft(stars) + const Offset(48 * 3 + 10, 20),
    );
    await settle(tester);
    expect(find.text('3.5 stars'), findsOneWidget);
    await tester.tap(find.text('Save to diary'));
    await settle(tester);
    expect(find.text('Your entry'), findsOneWidget);
    expect(find.byTooltip('Add to watchlist'), findsOneWidget);
    await close(tester);
  });

  testWidgets('a deleted entry can be restored', (tester) async {
    await launch(tester);
    await tester.open(find.text('Grandmaster of Naps'));
    await tester.open(find.byTooltip('Delete entry'));
    expect(find.text('Your entry'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Your entry'), findsOneWidget);
    await close(tester);
  });
}
