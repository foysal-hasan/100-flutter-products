import 'package:fastwindow/app.dart';
import 'package:fastwindow/data/mock_seed.dart';

import 'support/test_app.dart';

/// Ends the running fast and returns to the timer.
Future<void> _endFast(WidgetTester t) async {
  await t.open(find.textContaining('End fast'));
  await t.open(find.text('Finish'));
  await t.open(find.byType(BackButton));
}

void main() => screenTour(
  name: 'fastwindow',
  seed: mockSeed,
  app: (services) => FastWindowApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('timer', (t) async {}),
    Shot('adjust_fast', (t) => t.open(find.byTooltip('Adjust fast'))),
    Shot('fast_note', (t) async {
      await t.open(find.byTooltip('Add note'));
      await t.open(find.text('Easy'));
    }),
    Shot('end_fast', (t) async {
      await t.open(find.textContaining('End fast'));
      await t.open(find.text('Easy'));
    }),
    Shot('eating_window', (t) async {
      await _endFast(t);
      await t.drag(find.byType(ListView).first, const Offset(0, 2000));
    }),
    Shot('safety', (t) async {
      await _endFast(t);
      await t.open(find.textContaining(RegExp(r'^Start \d+ hour fast')));
      await t.open(find.text('All of this applies to me'));
    }),
    Shot('diary', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Previous day'));
      await t.open(find.byTooltip('Previous day'));
    }),
    Shot('add_meal', (t) async {
      await t.tab(1);
      await t.open(find.text('Add meal'));
    }),
    Shot('water', (t) async {
      await t.tab(1);
      await t.open(find.text('Every drink'));
    }),
    Shot('week_plan', (t) => t.tab(2)),
    Shot('day_plan', (t) async {
      await t.tab(2);
      await t.open(find.text('Wednesday'));
    }),
    Shot('plans', (t) async {
      await t.tab(2);
      await t.open(find.text('Use a ready-made plan'));
    }),
    Shot('history', (t) => t.tab(3)),
    Shot('fast_detail', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('Busy morning'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('challenges', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Challenges'));
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('week_recap', (t) async {
      await t.open(find.byTooltip('Updates'));
      await t.open(find.textContaining('Week of'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('timer_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
