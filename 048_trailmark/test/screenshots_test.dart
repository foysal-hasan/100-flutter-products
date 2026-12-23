import 'package:trailmark/app.dart';
import 'package:trailmark/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _trail(WidgetTester t, String name) async {
  await t.enterText(find.byType(TextField), name);
  await settle(t);
  await t.open(find.text(name).last);
}

void main() => screenTour(
  name: 'trailmark',
  seed: mockSeed,
  app: (services) => TrailMarkApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_daylight',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('explore', (t) async {}),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('trail_detail', (t) => _trail(t, 'Greycrown Summit')),
    Shot('trail_map', (t) async {
      await _trail(t, 'Coppermine Ridge');
      await t.open(find.text('Open map'));
    }),
    Shot('conditions', (t) async {
      await _trail(t, 'Whisper Falls');
      await t.open(find.text('Reports'));
    }),
    Shot('save_to_list', (t) async {
      await _trail(t, 'Ember Gorge');
      await t.open(find.byTooltip('Save Ember Gorge to a list'));
    }),
    Shot('live_hike', (t) async {
      await _trail(t, 'Lantern Lake Shore');
      await t.open(find.text('Start hike'));
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(seconds: 10));
      }
    }),
    Shot('hike_summary', (t) async {
      await t.tab(2);
      await t.open(find.text('All 14'));
      await t.open(find.text('Whisper Falls'));
    }),
    Shot('plans', (t) => t.tab(1)),
    Shot('plan_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Beacon Hill at Dawn'));
    }),
    Shot('plan_form', (t) async {
      await _trail(t, 'Old Shepherd Way');
      await t.open(find.widgetWithText(OutlinedButton, 'Plan'));
    }),
    Shot('log', (t) => t.tab(2)),
    Shot('history', (t) async {
      await t.tab(2);
      await t.open(find.text('All 14'));
    }),
    Shot('awards', (t) async {
      await t.tab(2);
      await t.open(find.text('Awards'));
    }),
    Shot('lists', (t) => t.tab(3)),
    Shot('list_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('With the kids'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('explore_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
