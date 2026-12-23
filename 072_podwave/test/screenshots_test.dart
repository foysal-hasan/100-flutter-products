import 'package:podwave/app.dart';
import 'package:podwave/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _play(WidgetTester t) async {
  await t.open(find.byTooltip('Play episode'));
}

Future<void> _library(WidgetTester t, String entry) async {
  await t.tab(3);
  await t.open(find.text(entry));
}

void main() => screenTour(
  name: 'podwave',
  seed: mockSeed,
  app: (services) => PodwaveApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_chapters', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('listen', (t) async {}),
    Shot(
      'new_episodes',
      (t) => t.open(find.textContaining(RegExp(r'^All \d'))),
    ),
    Shot('discover', (t) => t.tab(1)),
    Shot('topic', (t) async {
      await t.tab(1);
      await t.open(find.widgetWithText(ActionChip, 'Mystery'));
    }),
    Shot('search', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).hitTestable(), 'winter');
    }),
    Shot('show', (t) async {
      await t.tab(3);
      await t.open(find.text('Cold Harbour'));
    }),
    Shot('show_settings', (t) async {
      await t.tab(3);
      await t.open(find.text('Stack & Tea'));
      await t.open(find.byTooltip('Show settings'));
    }),
    Shot('episode', (t) => t.open(find.text('The missing violin').first)),
    Shot('player', (t) async {
      await _play(t);
      await t.open(find.textContaining(RegExp(r'\d left$')));
    }),
    Shot('sleep_timer', (t) async {
      await _play(t);
      await t.open(find.textContaining(RegExp(r'\d left$')));
      await t.open(find.text('Sleep'));
    }),
    Shot('queue', (t) async {
      for (final title in ['Why naps work', 'Bread, salt and patience']) {
        await t.open(find.text(title));
        await t.open(find.text('Queue').last);
        await t.open(find.byType(BackButton));
      }
      await _play(t);
      await t.tab(2);
    }),
    Shot('library', (t) => t.tab(3)),
    Shot('smart_playlists', (t) => _library(t, 'Smart playlists')),
    Shot('playlist_editor', (t) async {
      await _library(t, 'Smart playlists');
      await t.open(find.text('Morning commute'));
      await t.open(find.byTooltip('Edit rules'));
    }),
    Shot('downloads', (t) => _library(t, 'Downloads')),
    Shot('bookmarks', (t) => _library(t, 'Bookmarks')),
    Shot('history', (t) => _library(t, 'History and stars')),
    Shot('stats', (t) => _library(t, 'Stats')),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('listen_light', (t) async {}, mode: ThemeMode.light),
  ],
);
