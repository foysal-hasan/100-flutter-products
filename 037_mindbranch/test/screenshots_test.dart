import 'package:mindbranch/app.dart';
import 'package:mindbranch/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _podcast(WidgetTester t) => t.open(find.text('Launch a podcast'));

Future<void> _library(WidgetTester t, String entry) async {
  await t.open(find.byTooltip('Library'));
  await t.open(find.text(entry));
}

void main() => screenTour(
  name: 'mindbranch',
  seed: mockSeed,
  app: (services) => MindBranchApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('maps', (t) async {}),
    Shot('map_editor', _podcast),
    Shot('idea_selected', (t) async {
      await _podcast(t);
      await t.open(find.text('Guests'));
    }),
    Shot('balanced_map', (t) => t.open(find.text('Product strategy'))),
    Shot('arrange', (t) async {
      await _podcast(t);
      await t.open(find.byTooltip('Arrange'));
    }),
    Shot('idea_details', (t) async {
      await t.tab(1);
      await t.open(find.text('Write invitation'));
    }),
    Shot('outline', (t) async {
      await _podcast(t);
      await t.open(find.byTooltip('Outline'));
      await t.open(find.text('Topic list'));
    }),
    Shot('present', (t) async {
      await _podcast(t);
      await t.open(find.byTooltip('Present'));
      await t.open(find.byTooltip('Next'));
    }),
    Shot('map_details', (t) async {
      await _podcast(t);
      await t.open(find.byTooltip('Map details'));
    }),
    Shot('versions', (t) async {
      await _podcast(t);
      await t.open(find.byTooltip('Map details'));
      await t.open(find.text('Versions'));
    }),
    Shot('tasks', (t) => t.tab(1)),
    Shot('ideas', (t) => t.tab(2)),
    Shot('templates', (t) => t.tab(3)),
    Shot('template_preview', (t) async {
      await t.tab(3);
      await t.open(find.text('Project plan'));
    }),
    Shot('new_map', (t) => t.open(find.text('New map'))),
    Shot('brainstorm', (t) async {
      await t.open(find.text('New map'));
      await t.open(find.text('Brainstorm'));
      await t.enterText(
        find.byKey(const ValueKey('question')),
        'How could the studio open on Sundays?',
      );
      await settle(t);
      await t.open(find.text('Start'));
      for (final idea in const [
        'Honesty box',
        'Student shifts',
        'Rota swap',
        'Morning only',
        'Self check-in',
      ]) {
        await t.enterText(find.byKey(const ValueKey('idea')), idea);
        await t.tap(find.byTooltip('Add'));
        await settle(t);
      }
    }),
    Shot('import_outline', (t) async {
      await t.open(find.text('New map'));
      await t.open(find.text('From an outline'));
      await t.enterText(
        find.byKey(const ValueKey('outline_text')),
        'Summer workshop\n  Topics\n    Glazing\n    Hand building\n'
        '  Room\n    [ ] Book by June\n  Price',
      );
    }),
    Shot('folders', (t) => _library(t, 'Folders')),
    Shot('trash', (t) => _library(t, 'Trash')),
    Shot('settings', (t) => _library(t, 'Settings')),
    Shot('maps_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('map_editor_dark', _podcast, mode: ThemeMode.dark),
  ],
);
