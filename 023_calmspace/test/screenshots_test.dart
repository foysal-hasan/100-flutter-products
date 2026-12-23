import 'package:calmspace/app.dart';
import 'package:calmspace/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _session(WidgetTester t, String title) async {
  await t.tab(1);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'calmspace',
  seed: mockSeed,
  app: (services) => CalmspaceApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_mood',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('check_in', (t) async {
      await t.open(find.byTooltip('Check in again'));
      await t.tap(find.text('Good'));
    }),
    Shot('explore', (t) => t.tab(1)),
    Shot('explore_filtered', (t) async {
      await t.tab(1);
      await t.open(find.text('Sleep'));
    }),
    Shot('session', (t) => _session(t, 'Quiet the Storm')),
    Shot('player', (t) async {
      await _session(t, 'Quiet the Storm');
      await t.tap(find.text('Begin'));
      await settle(t);
      await t.pump(const Duration(seconds: 20));
    }),
    Shot('reflection', (t) async {
      await _session(t, 'Quiet the Storm');
      await t.tap(find.text('Begin'));
      await settle(t);
      for (var i = 0; i < 61; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      await t.open(find.text('Finish and save'));
      await t.open(find.text('Good'));
    }),
    Shot('guide', (t) async {
      await _session(t, 'Quiet the Storm');
      await t.open(find.text('Breath and beginnings'));
    }),
    Shot('course', (t) => _session(t, 'Seven Quiet Days')),
    Shot('breathe', (t) => t.tab(2)),
    Shot('new_rhythm', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('New rhythm'));
    }),
    Shot('silent_timers', (t) async {
      await t.tab(2);
      await t.open(find.text('Sit in silence'));
    }),
    Shot('journey', (t) => t.tab(3)),
    Shot('mood', (t) async {
      await t.tab(3);
      await t.open(find.text('Mood'));
    }),
    Shot('journal', (t) async {
      await t.tab(3);
      await t.open(find.text('Journal'));
    }),
    Shot('journal_entry', (t) async {
      await t.tab(3);
      await t.open(find.text('Journal'));
      await t.open(find.textContaining('My shoulders dropped'));
    }),
    Shot('milestones', (t) async {
      await t.tab(3);
      await t.open(find.text('Milestones'));
    }),
    Shot('letters', (t) => t.open(find.byTooltip('Letters'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
