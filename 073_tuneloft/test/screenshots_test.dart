import 'package:tuneloft/app.dart';
import 'package:tuneloft/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _playlist(WidgetTester t) async {
  await t.tab(2);
  await t.open(find.text('Late train home').hitTestable());
}

/// Plays the playlist and opens the player on its first song, Bus 49.
Future<void> _player(WidgetTester t) async {
  await _playlist(t);
  await t.open(find.text('Play'));
  await t.open(find.byKey(const ValueKey('mini_player')).hitTestable());
  await t.tapAt(t.getCenter(find.byType(Slider)));
  await settle(t);
}

void main() => screenTour(
  name: 'tuneloft',
  seed: mockSeed,
  app: (services) => TuneloftApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_lyrics',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('mix', (t) => t.open(find.textContaining(' mix'))),
    Shot('new_releases', (t) => t.open(find.byTooltip('New releases'))),
    Shot('search', (t) => t.tab(1)),
    Shot('genre', (t) async {
      await t.tab(1);
      await t.open(find.text('Dream pop'));
    }),
    Shot('search_lyrics', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).hitTestable(), 'rain');
    }),
    Shot('artist', (t) async {
      await t.tab(1);
      await t.open(find.text('Marlo Vance'));
    }),
    Shot('album', (t) => t.open(find.text('Paper Moons'))),
    Shot('library', (t) => t.tab(2)),
    Shot('liked_songs', (t) async {
      await t.tab(2);
      await t.open(find.text('Liked songs'));
    }),
    Shot('playlist', _playlist),
    Shot('song_menu', (t) async {
      await _playlist(t);
      await t.open(find.byTooltip('More for Bus 49'));
    }),
    Shot('add_songs', (t) async {
      await _playlist(t);
      await t.open(find.byTooltip('Add songs'));
    }),
    Shot('now_playing', _player),
    Shot('lyrics', (t) async {
      await _player(t);
      await t.open(find.text('Lyrics'));
    }),
    Shot('queue', (t) async {
      await _player(t);
      await t.open(find.byTooltip('Queue'));
    }),
    Shot('equalizer', (t) async {
      await _player(t);
      await t.open(find.byTooltip('Equalizer'));
      await t.open(find.text('Acoustic'));
    }),
    Shot('replay', (t) => t.tab(3)),
    Shot('history', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('History'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_light', (t) async {}, mode: ThemeMode.light),
  ],
);
