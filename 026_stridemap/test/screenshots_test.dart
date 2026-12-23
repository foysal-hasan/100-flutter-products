import 'package:stridemap/app.dart';
import 'package:stridemap/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'stridemap',
  seed: mockSeed,
  app: (services) => StrideMapApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('run_setup', (t) async {
      await t.open(find.text('Change'));
      await t.open(find.text('Riverside loop').last);
    }),
    Shot('live_run', (t) async {
      await t.tab(4);
      await t.open(find.text('Routes'));
      await t.open(find.text('Riverside loop'));
      await t.open(find.text('Race your best'));
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 75; i++) {
        await t.pump(const Duration(seconds: 1));
      }
    }),
    Shot('finish_run', (t) async {
      await t.open(find.text('START'));
      for (var i = 0; i < 190; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      await t.open(find.text('Finish'));
    }),
    Shot('plan', (t) => t.tab(1)),
    Shot('workout', (t) async {
      await t.tab(1);
      await t.open(find.text('Today').first);
    }),
    Shot('edit_workout', (t) async {
      await t.tab(1);
      await t.open(find.text('Today').first);
      await t.open(find.text('Edit'));
    }),
    Shot('plan_builder', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Build a plan'));
    }),
    Shot('race', (t) async {
      await t.tab(1);
      await t.open(find.text('Lakeside 10K'));
    }),
    Shot('edit_race', (t) async {
      await t.tab(1);
      await t.open(find.text('Lakeside 10K'));
      await t.open(find.byTooltip('Edit race'));
    }),
    Shot('runs', (t) => t.tab(2)),
    Shot('run_filter', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('run_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Tempo by the canal'));
    }),
    Shot('log_run', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Log a run'));
    }),
    Shot('progress', (t) => t.tab(3)),
    Shot('record', (t) async {
      await t.tab(3);
      await t.open(find.text('5 km'));
    }),
    Shot('shoes', (t) => t.tab(4)),
    Shot('shoe_detail', (t) async {
      await t.tab(4);
      await t.open(find.text('Cloudstep 3'));
    }),
    Shot('edit_shoes', (t) async {
      await t.tab(4);
      await t.open(find.text('Cloudstep 3'));
      await t.open(find.byTooltip('Edit shoes'));
    }),
    Shot('route_detail', (t) async {
      await t.tab(4);
      await t.open(find.text('Routes'));
      await t.open(find.text('Riverside loop'));
    }),
    Shot('activity', (t) => t.open(find.byTooltip('Activity'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_light', (t) async {}, mode: ThemeMode.light),
  ],
);
