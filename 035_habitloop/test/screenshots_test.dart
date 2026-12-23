import 'package:habitloop/app.dart';
import 'package:habitloop/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _habit(WidgetTester t, String name) async {
  await t.tab(1);
  await t.open(find.text(name));
}

void main() => screenTour(
  name: 'habitloop',
  seed: mockSeed,
  app: (services) => HabitloopApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('log_amount', (t) async {
      await _habit(t, 'Drink water');
      await t.open(find.textContaining('Log today'));
    }),
    Shot('routine', (t) async {
      await t.open(find.text('Start routine'));
    }),
    Shot('check_in', (t) => t.open(find.text('How was the day?'))),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('habits', (t) => t.tab(1)),
    Shot('library', (t) async {
      await t.tab(1);
      await t.open(find.text('New habit'));
    }),
    Shot('new_habit', (t) async {
      await t.tab(1);
      await t.open(find.text('New habit'));
      await t.open(find.text('Walk 30 minutes'));
    }),
    Shot('habit', (t) => _habit(t, 'Meditate')),
    Shot('breaks', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Breaks'));
    }),
    Shot('take_a_break', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Breaks'));
      await t.open(find.text('Take a break'));
    }),
    Shot('challenges', (t) => t.tab(2)),
    Shot('challenge', (t) async {
      await t.tab(2);
      await t.open(find.text('Thirty days of reading'));
    }),
    Shot('new_challenge', (t) async {
      await _habit(t, 'Morning run');
      await t.open(find.text('Start one'));
    }),
    Shot('badges', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Badges'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('insights_mood', (t) async {
      await t.tab(3);
      await t.drag(find.text('Last 16 weeks'), const Offset(0, -560));
    }),
    Shot('weekly_review', (t) async {
      await t.tab(3);
      await t.open(find.text('Open weekly review'));
      await t.open(find.byTooltip('Week before'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
