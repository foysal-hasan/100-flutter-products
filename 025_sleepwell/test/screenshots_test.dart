import 'package:sleepwell/app.dart';
import 'package:sleepwell/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _trend(WidgetTester t, String title) async {
  await t.tab(3);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'sleepwell',
  seed: mockSeed,
  app: (services) => SleepwellApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_habits',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('wind_down', (t) => t.open(find.text('Wind down').last)),
    Shot('sleep_mode', (t) => t.open(find.text('Go to bed'))),
    Shot('log_sleep', (t) => t.open(find.text('Log sleep'))),
    Shot('night', (t) async {
      await t.tab(1);
      await t.open(find.text('Coffee at five was a mistake.'));
    }),
    Shot('diary', (t) => t.tab(1)),
    Shot('log_nap', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Add'));
      await t.open(find.text('Log a nap'));
    }),
    Shot('dreams', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Dreams'));
    }),
    Shot('dream', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Dreams'));
      await t.open(find.text('Flying, badly'));
    }),
    Shot('bedtime', (t) => t.tab(2)),
    Shot('cycle_calculator', (t) async {
      await t.tab(2);
      await t.open(find.text('Sleep cycle calculator'));
    }),
    Shot('trends', (t) => t.tab(3)),
    Shot('habits', (t) => _trend(t, 'What affects your sleep')),
    Shot('sleep_debt', (t) => _trend(t, 'Sleep debt')),
    Shot('weekly_report', (t) => _trend(t, 'Weekly report')),
    Shot('notices', (t) => t.open(find.byTooltip('Notices'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_light', (t) async {}, mode: ThemeMode.light),
  ],
);
