import 'package:podwave/app.dart';
import 'package:podwave/data/mappers.dart';
import 'package:podwave/data/mock_seed.dart';
import 'package:podwave/domain/library.dart';
import 'package:podwave/domain/listening.dart';
import 'package:podwave/domain/playback.dart';
import 'package:podwave/domain/podcast.dart';
import 'package:podwave/domain/smart_playlist.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 3, 30, 9);

Show show(String id, {bool followed = true}) => Show(
  id: id,
  title: id,
  host: '',
  topic: '',
  about: '',
  colorValue: 0,
  isSubscribed: followed,
);

Episode episode(
  String id, {
  String show = 's',
  int minutes = 30,
  int age = 1,
}) => Episode(
  id: id,
  showId: show,
  title: id,
  notes: '',
  duration: Duration(minutes: minutes),
  publishedAt: now.subtract(Duration(days: age)),
  chapters: const [
    Chapter('One', Duration.zero),
    Chapter('Two', Duration(minutes: 5)),
    Chapter('Three', Duration(minutes: 20)),
  ],
);

void main() {
  smokeTest(
    name: 'podwave',
    seed: mockSeed,
    app: (s) => PodwaveApp(services: s),
  );

  final episodes = mockSeed['episodes']!.map(episodeFromJson).toList();

  group('playback', () {
    test('speed scales progress and time left', () {
      final playback = Playback(
        current: episodes.first,
        isPlaying: true,
        speed: 2,
      );
      final next = playback.advance(const Duration(seconds: 10));
      expect(next.position, const Duration(seconds: 20));
      expect(playback.timeLeft, episodes.first.duration * 0.5);
    });

    test('finishing an episode rolls into the queue, then stops', () {
      final end = Playback(
        current: episodes[0],
        position: episodes[0].duration,
        isPlaying: true,
        queue: [episodes[1]],
      ).advance(const Duration(seconds: 1));
      expect(end.current, episodes[1]);
      expect(end.queue, isEmpty);
      expect(end.skip().isPlaying, isFalse);
    });

    test('the sleep timer pauses at its exact moment', () {
      final playback = Playback(
        current: episode('a'),
        isPlaying: true,
        speed: 2,
        sleepLeft: const Duration(seconds: 3),
      );
      final running = playback.advance(const Duration(seconds: 2));
      expect(running.isPlaying, isTrue);
      final asleep = running.advance(const Duration(seconds: 2));
      expect(asleep.isPlaying, isFalse);
      expect(asleep.hasSleepTimer, isFalse);
      expect(asleep.position, const Duration(seconds: 6));
    });

    test('sleeping at the end keeps the queue and does not start it', () {
      final end = Playback(
        current: episode('a'),
        position: const Duration(minutes: 30),
        isPlaying: true,
        queue: [episode('b')],
        sleepsAtEnd: true,
      ).advance(const Duration(seconds: 1));
      expect(end.current!.id, 'a');
      expect(end.isPlaying, isFalse);
      expect(end.queue, hasLength(1));
    });

    test('skipped credits end the episode early', () {
      final playback = Playback(
        current: episode('a'),
        position: const Duration(minutes: 29, seconds: 1),
        isPlaying: true,
        outroSkip: const Duration(minutes: 1),
        queue: [episode('b')],
      );
      expect(playback.advance(const Duration(seconds: 1)).current!.id, 'b');
    });

    test('previous chapter first returns to the start of the current one', () {
      final playback = Playback(
        current: episode('a'),
        position: const Duration(minutes: 8),
      );
      final once = playback.jumpChapter(-1);
      expect(once.position, const Duration(minutes: 5));
      expect(once.jumpChapter(-1).position, Duration.zero);
      final last = playback.jumpChapter(1);
      expect(last.position, const Duration(minutes: 20));
      expect(last.jumpChapter(1), last);
    });
  });

  test('the last thirty seconds count as finished', () {
    const state = EpisodeState(id: 'a');
    final e = episode('a');
    final open = state.listenedTo(const Duration(minutes: 29), e, now: now);
    expect(open.isInProgress, isTrue);
    final done = state.listenedTo(
      const Duration(minutes: 29, seconds: 30),
      e,
      now: now,
    );
    expect(done.isPlayed, isTrue);
    expect(done.position, Duration.zero);
  });

  group('library', () {
    Library library(List<EpisodeState> states, List<Episode> list) => Library(
      shows: [show('s'), show('other', followed: false)],
      episodes: list,
      states: states,
      now: now,
    );

    test('inbox holds only recent untouched episodes of followed shows', () {
      final result = library(
        const [
          EpisodeState(id: 'played', isPlayed: true),
          EpisodeState(id: 'started', position: Duration(minutes: 1)),
          EpisodeState(id: 'dismissed', isArchived: true),
        ],
        [
          episode('new', age: 2),
          episode('newer'),
          episode('old', age: 15),
          episode('foreign', show: 'other'),
          episode('played'),
          episode('started'),
          episode('dismissed'),
        ],
      ).inbox;
      expect(result.map((e) => e.id), ['newer', 'new']);
    });

    test('downloads respect the storage limit including pending ones', () {
      final a = episode('a', minutes: 60);
      final b = episode('b', minutes: 60);
      final size = a.megabytes;
      final lib = library(
        const [EpisodeState(id: 'a', isDownloaded: true, isPlayed: true)],
        [a, b],
      );
      expect(lib.downloadProblem(b, (size * 2).ceil()), isNull);
      expect(lib.downloadProblem(b, (size * 1.5).round()), isNotNull);
      expect(
        lib.downloadProblem(b, (size * 2).ceil(), pending: size),
        isNotNull,
      );
      expect(lib.removableDownloads.single.id, 'a');
    });

    test('smart playlists require every rule', () {
      final lib = library(
        const [
          EpisodeState(id: 'short', isStarred: true),
          EpisodeState(id: 'long', isStarred: true),
          EpisodeState(id: 'heard', isStarred: true, isPlayed: true),
        ],
        [
          episode('short', minutes: 20),
          episode('exact', minutes: 30, show: 'other'),
          episode('long', minutes: 31),
          episode('heard', minutes: 10),
        ],
      );
      const rules = SmartPlaylist(
        id: 'p',
        name: 'P',
        starredOnly: true,
        maxMinutes: 30,
      );
      expect(rules.resolve(lib).map((e) => e.id), ['short']);
      const other = SmartPlaylist(
        id: 'q',
        name: 'Q',
        maxMinutes: 30,
        showIds: {'other'},
      );
      expect(other.resolve(lib).map((e) => e.id), ['exact']);
      expect(SmartPlaylist.validateName('p ', [rules], null), isNotNull);
      expect(SmartPlaylist.validateName('p', [rules], 'p'), isNull);
    });
  });

  test('stats count saved time, streaks and shows', () {
    ListenSession session(String id, int daysAgo, int listened, int covered) =>
        ListenSession(
          id: '$id$daysAgo',
          episodeId: id,
          day: DateTime(now.year, now.month, now.day - daysAgo),
          listened: Duration(minutes: listened),
          covered: Duration(minutes: covered),
        );
    final stats = ListeningStats([
      session('a', 1, 10, 20),
      session('b', 2, 30, 24),
      session('a', 4, 5, 5),
    ], now: now);
    expect(stats.streak, 2);
    expect(stats.saved, const Duration(minutes: 10));
    expect(stats.listenedWithin(3), const Duration(minutes: 40));
    expect(
      stats.byShow([episode('a', show: 'x'), episode('b', show: 'y')]).first.$1,
      'y',
    );
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'podwave',
    seed: mockSeed,
    app: (s) => PodwaveApp(services: s),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('resuming opens the player where the listener stopped', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.byTooltip('Play episode').first);
    await settle(tester);
    await tester.tap(find.textContaining(RegExp(r'\d left$')).first);
    await settle(tester);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.textContaining('18:'), findsWidgets);
    await tester.tap(find.byTooltip('Pause').last);
    await settle(tester);
    expect(find.byTooltip('Play'), findsWidgets);
    await close(tester);
  });

  testWidgets('a new smart playlist is validated, saved and listed', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Library'));
    await settle(tester);
    await tester.tap(find.text('Smart playlists'));
    await settle(tester);
    await tester.tap(find.text('New playlist'));
    await settle(tester);
    await tester.tap(find.textContaining('match now'));
    await settle(tester);
    expect(find.text('Name your playlist'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Washing up');
    await tester.tap(find.textContaining('match now'));
    await settle(tester);
    expect(find.text('Washing up'), findsOneWidget);
    await close(tester);
  });

  testWidgets('clearing the queue can be undone', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Queue'));
    await settle(tester);
    expect(find.text('The lighthouse that moved'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear queue'));
    await settle(tester);
    expect(find.text('Queue is empty'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('The lighthouse that moved'), findsOneWidget);
    await close(tester);
  });
}
