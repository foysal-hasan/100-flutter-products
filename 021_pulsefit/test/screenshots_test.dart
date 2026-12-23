import 'package:pulsefit/app.dart';
import 'package:pulsefit/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _start(WidgetTester t) async {
  await t.open(find.text('View workout'));
  await t.open(find.text('Start workout'));
}

Future<void> _finishEarly(WidgetTester t) async {
  await _start(t);
  await t.open(find.text('Log set'));
  await t.tap(find.text('Finish'));
  await settle(t);
  await t.tap(find.text('Finish').last);
  await settle(t);
}

void main() => screenTour(
  name: 'pulsefit',
  seed: mockSeed,
  app: (services) => PulsefitApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('train', (t) async {}),
    Shot('program', (t) => t.open(find.text('View workout'))),
    Shot('live_set', _start),
    Shot('plate_calculator', (t) async {
      await _start(t);
      await t.open(find.byTooltip('Plate calculator'));
    }),
    Shot('rest_timer', (t) async {
      await _start(t);
      await t.open(find.text('Log set'));
    }),
    Shot('summary', _finishEarly),
    Shot('plan', (t) => t.tab(1)),
    Shot('programs', (t) => t.tab(2)),
    Shot('program_editor', (t) async {
      await t.tab(2);
      await t.open(find.text('Yours').first);
      await t.open(find.text('Hotel Gym'));
      await t.open(find.byTooltip('Edit program'));
    }),
    Shot('exercises', (t) async {
      await t.tab(2);
      await t.open(find.text('Exercises'));
    }),
    Shot('exercise_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Exercises'));
      await t.open(find.text('Back squat'));
    }),
    Shot('new_exercise', (t) async {
      await t.tab(2);
      await t.open(find.text('Exercises'));
      await t.open(find.byTooltip('New exercise'));
    }),
    Shot('progress', (t) => t.tab(3)),
    Shot('muscle_balance', (t) async {
      await t.tab(3);
      await t.open(find.text('Muscle balance'));
    }),
    Shot('body', (t) async {
      await t.tab(3);
      await t.open(find.text('Body'));
    }),
    Shot('weigh_in', (t) async {
      await t.tab(3);
      await t.open(find.text('Body'));
      await t.tap(find.text('Weigh in'));
    }),
    Shot('milestones', (t) async {
      await t.tab(3);
      await t.open(find.text('Milestones'));
    }),
    Shot('history', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('History'));
    }),
    Shot('workout_detail', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('History'));
      await t.open(find.textContaining('min ·'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('train_light', (t) async {}, mode: ThemeMode.light),
  ],
);
