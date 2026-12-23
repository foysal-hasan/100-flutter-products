import 'package:volunteerly/app.dart';
import 'package:volunteerly/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'volunteerly',
  seed: mockSeed,
  app: (services) => VolunteerlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('impact', (t) async {}),
    Shot('badges', (t) => t.open(find.text('See all'))),
    Shot('hours', (t) => t.open(find.text('All hours'))),
    Shot('certificate', (t) async {
      await t.open(find.text('All hours'));
      await t.open(find.byTooltip('Certificate'));
    }),
    Shot('log_hours', (t) => t.open(find.byTooltip('Log hours'))),
    Shot('what_suits_you', (t) => t.open(find.text('Improve'))),
    Shot('discover', (t) => t.tab(1)),
    Shot('filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('activity', (t) async {
      await t.tab(1);
      await t.open(find.text('Serve community supper'));
    }),
    Shot('organisation', (t) async {
      await t.tab(1);
      await t.open(find.text('Serve community supper'));
      await t.open(find.text('Long Table Kitchen'));
    }),
    Shot('shifts', (t) => t.tab(2)),
    Shot('shift', (t) async {
      await t.tab(2);
      await t.open(find.text('Plant a riverside hedge'));
    }),
    Shot('confirm_hours', (t) async {
      await t.tab(2);
      await t.open(find.text('Confirm hours'));
    }),
    Shot('organise', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Organise something'));
    }),
    Shot('attendance', (t) async {
      await t.tab(2);
      await t.open(find.text('Elm Court garden morning'));
      await t.open(find.text('Who came?'));
    }),
    Shot('crew', (t) => t.tab(3)),
    Shot('member', (t) async {
      await t.tab(3);
      await t.open(find.text('June Abbott'));
    }),
    Shot('inbox', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('muted_and_blocked', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Muted and blocked'));
    }),
    Shot('impact_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
