import 'dart:math';

import 'package:tuneloft/app.dart';
import 'package:tuneloft/data/mappers.dart';
import 'package:tuneloft/data/mock_seed.dart';
import 'package:tuneloft/domain/equalizer.dart';
import 'package:tuneloft/domain/listening.dart';
import 'package:tuneloft/domain/music.dart';
import 'package:tuneloft/domain/playback.dart';
import 'package:tuneloft/domain/playlist.dart';
import 'package:tuneloft/domain/recommendations.dart';

import 'support/test_app.dart';

final now = DateTime(2026, 3, 30, 9);

Track song(
  String id, {
  String genre = 'Folk',
  String artist = 'x',
  int bpm = 100,
  double energy = .5,
}) => Track(
  id: id,
  title: id,
  artist: artist,
  artistId: artist,
  album: '',
  colorValue: 0,
  genre: genre,
  bpm: bpm,
  energy: energy,
  duration: const Duration(minutes: 3),
);

void main() {
  smokeTest(
    name: 'tuneloft',
    seed: mockSeed,
    app: (s) => TuneloftApp(services: s),
  );

  final tracks = mockSeed['tracks']!.map(trackFromJson).toList();
  const second = Duration(seconds: 1);

  group('playback', () {
    test('stops after the last track unless repeating', () {
      final last = Playback(
        queue: tracks.take(2).toList(),
        index: 1,
        isPlaying: true,
      );
      expect(last.skipNext().isPlaying, isFalse);
      expect(
        last.copyWith(repeat: QueueRepeat.all).skipNext().isPlaying,
        isTrue,
      );
    });

    test('repeat one restarts the song, but skipping leaves it', () {
      final playing = Playback(
        queue: [song('a'), song('b')],
        position: const Duration(minutes: 3),
        isPlaying: true,
        repeat: QueueRepeat.one,
      );
      final after = playing.advance(second);
      expect(after.current!.id, 'a');
      expect(after.position, Duration.zero);
      expect(playing.skipNext().current!.id, 'b');
    });

    test('crossfade starts the next song early, never the last one', () {
      final playing = Playback(
        queue: [song('a'), song('b')],
        position: const Duration(minutes: 2, seconds: 55),
        isPlaying: true,
        crossfade: const Duration(seconds: 5),
      );
      expect(playing.advance(second).current!.id, 'b');
      expect(playing.copyWith(index: 1).advance(second).index, 1);
    });

    test('unshuffling restores the order around the current song', () {
      final queue = [for (var i = 0; i < 8; i++) song('$i')];
      final playing = Playback(queue: queue, index: 3);
      final shuffled = playing.toggleShuffle(Random(1));
      expect(shuffled.current!.id, '3');
      expect(shuffled.queue.toSet(), queue.toSet());
      expect(shuffled.queue, isNot(queue));
      final moved = shuffled.skipNext();
      final restored = moved.toggleShuffle(Random(1));
      expect(restored.queue, queue);
      expect(restored.current, moved.current);
    });

    test('songs added while shuffled survive unshuffling', () {
      final shuffled = Playback(
        queue: [song('a'), song('b')],
      ).toggleShuffle(Random(2)).enqueue([song('c')], next: true);
      expect(shuffled.queue[1].id, 'c');
      final restored = shuffled.toggleShuffle(Random(2));
      expect(restored.queue.map((t) => t.id), ['a', 'b', 'c']);
    });

    test('the current song cannot be removed and the index follows', () {
      final playing = Playback(
        queue: [song('a'), song('b'), song('c')],
        index: 1,
      );
      expect(playing.removeAt(1), playing);
      final removed = playing.removeAt(0);
      expect(removed.current!.id, 'b');
      expect(removed.index, 0);
      expect(
        Playback(
          queue: [song('a'), song('b'), song('c')],
        ).moveUpNext(0, 1).upNext.map((t) => t.id),
        ['c', 'b'],
      );
    });

    test('the sleep timer pauses', () {
      final playing = Playback(
        queue: [song('a')],
        isPlaying: true,
        sleepLeft: const Duration(seconds: 2),
      );
      final once = playing.advance(second);
      expect(once.isPlaying, isTrue);
      expect(once.advance(second).isPlaying, isFalse);
      expect(once.advance(second).sleepLeft, isNull);
    });
  });

  test('playlist toggles, reorders and ignores unknown tracks', () {
    const playlist = Playlist(
      id: 'p',
      name: 'Mix',
      trackIds: ['t00', 'gone', 't01'],
    );
    expect(playlist.resolve(tracks).length, 2);
    expect(playlist.toggled('t00').trackIds, ['gone', 't01']);
    expect(playlist.moved(0, 2).trackIds, ['gone', 't01', 't00']);
    expect(playlist.withAll(['t01', 't02']).trackIds, hasLength(4));
    expect(Playlist.validateName(' mix', [playlist]), isNotNull);
    expect(Playlist.validateName('mix', [playlist], editingId: 'p'), isNull);
  });

  test('radio prefers the genre and limits songs per artist', () {
    final library = [
      song('seed'),
      for (var i = 0; i < 5; i++) song('folk$i', artist: 'y'),
      song('jazz', genre: 'Jazz', artist: 'z'),
    ];
    final radio = similarTo([library.first], library, count: 4);
    expect(radio.map((t) => t.id), isNot(contains('seed')));
    expect(radio.where((t) => t.artistId == 'y'), hasLength(3));
    expect(radio.last.id, 'jazz');
    expect(similarTo(const [], library), isEmpty);
  });

  group('replay', () {
    Play play(String track, int daysAgo, [int hour = 21]) => Play(
      id: '$track$daysAgo$hour',
      trackId: track,
      at: DateTime(now.year, now.month, now.day - daysAgo, hour),
    );

    test('a play counts after 30 seconds or half of a short song', () {
      const length = Duration(minutes: 3);
      expect(Play.counts(const Duration(seconds: 29), length), isFalse);
      expect(Play.counts(const Duration(seconds: 30), length), isTrue);
      expect(
        Play.counts(const Duration(seconds: 20), const Duration(seconds: 40)),
        isTrue,
      );
    });

    test('ranks within the range and skips deleted songs', () {
      final plays = [
        play('a', 0, 8),
        play('a', 6),
        play('b', 7),
        play('b', 8),
        play('b', 9),
        play('gone', 1),
      ];
      final library = [song('a'), song('b')];
      final week = Replay(plays, library, range: ReplayRange.week, now: now);
      expect(week.topTracks.single, Ranked(library[0], 2));
      final all = Replay(plays, library, now: now);
      expect(all.topTracks.first.item.id, 'b');
      expect(all.listened, const Duration(minutes: 15));
      expect(all.byTimeOfDay[7], 4);
      expect(all.recent.map((t) => t.id), ['a', 'b']);
    });

    test('mixes start with favourites and add unplayed songs', () {
      final library = [
        song('fav'),
        song('fresh', artist: 'y'),
        song('jazz', genre: 'Jazz'),
      ];
      final mixes = dailyMixes(
        Replay([play('fav', 1)], library, now: now),
        library,
      );
      expect(mixes.single.genre, 'Folk');
      expect(mixes.single.tracks.first.id, 'fav');
      expect(mixes.single.tracks[1].id, 'fresh');
    });
  });

  test('equalizer names custom curves and protects against clipping', () {
    const flat = Equalizer();
    final bass = flat.usePreset('Bass boost');
    expect(bass.preamp, -8);
    expect(bass.toggled().preamp, 0);
    final custom = bass.withBand(0, 40);
    expect(custom.preset, Equalizer.custom);
    expect(custom.gains.first, Equalizer.maxGain);
    expect(custom.withBand(0, 8).preset, 'Bass boost');
  });

  test('new releases come only from followed artists within the window', () {
    final albums = mockSeed['albums']!.map(albumFromJson).toList();
    final artists = mockSeed['artists']!.map(artistFromJson).toList();
    final releases = newReleases(albums, artists, now: DateTime.now());
    expect(releases.map((a) => a.title), [
      'The Glass Pier',
      'Kind Hands, Live',
    ]);
  });

  Future<void> launch(WidgetTester tester) => pumpTestApp(
    tester,
    name: 'tuneloft',
    seed: mockSeed,
    app: (s) => TuneloftApp(services: s),
  );

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('album playback opens the now playing screen', (tester) async {
    await launch(tester);
    await tester.tap(find.text('Paper Moons').first);
    await settle(tester);
    await tester.tap(find.text('Play').last);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('mini_player')).last);
    await settle(tester);
    expect(find.text('Now playing'), findsOneWidget);
    expect(find.text('From Paper Moons'), findsOneWidget);
    await tester.tap(find.byTooltip('Pause').last);
    await settle(tester);
    expect(find.byTooltip('Resume'), findsWidgets);
    await close(tester);
  });

  testWidgets('a playlist is created, listed and restored after deletion', (
    tester,
  ) async {
    await launch(tester);
    await tester.tap(find.text('Library'));
    await settle(tester);
    await tester.tap(find.byTooltip('New playlist'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField).first, 'Deep focus');
    await tester.tap(find.text('Save'));
    await settle(tester);
    expect(find.textContaining('already have a playlist'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Rainy window');
    await tester.tap(find.text('Save'));
    await settle(tester);
    await tester.tap(find.text('Rainy window').last);
    await settle(tester);
    await tester.tap(find.byTooltip('Delete playlist'));
    await settle(tester);
    expect(find.text('Rainy window'), findsNothing);
    await tester.tap(find.text('Undo'));
    await settle(tester);
    expect(find.text('Rainy window'), findsWidgets);
    await close(tester);
  });
}
