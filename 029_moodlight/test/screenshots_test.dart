import 'package:moodlight/app.dart';
import 'package:moodlight/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'moodlight',
  seed: mockSeed,
  app: (services) => MoodlightApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('check_in', (t) async {
      await t.open(find.text('Good').first);
      await t.open(find.text('Grateful'));
      await t.open(find.text('Friends').last);
      await t.drag(find.byType(ListView).last, const Offset(0, 2400));
    }),
    Shot('checked_in', (t) async {
      await t.open(find.text('Great').first);
      await t.open(find.text('Joyful').last);
      await t.open(find.text('Music').last);
      await t.open(find.text('Save check-in'));
      await t.drag(find.byType(ListView).first, const Offset(0, 2400));
    }),
    Shot('day', (t) async {
      final day = DateTime.now().subtract(const Duration(days: 2));
      await t.open(find.text(Fmt.pattern('E', day).substring(0, 2)));
    }),
    Shot('month', (t) => t.tab(1)),
    Shot('year', (t) async {
      await t.tab(1);
      await t.open(find.text('Year'));
    }),
    Shot('journal', (t) => t.tab(2)),
    Shot('filter', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Filter'));
    }),
    Shot('entry', (t) async {
      await t.tab(2);
      await t.enterText(find.byType(TextField).hitTestable(), 'ridge');
      await settle(t);
      await t.open(find.textContaining('Reached the ridge').hitTestable());
    }),
    Shot('reflections', (t) async {
      await t.tab(2);
      await t.open(find.text('Reflections'));
    }),
    Shot('write_reflection', (t) async {
      await t.open(find.text('A question for today'));
      await t.enterText(
        find.byType(TextField).hitTestable(),
        'The ten minutes on the balcony before everyone woke up.',
      );
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('activity', (t) async {
      await t.tab(3);
      await t.open(find.text('Friends'));
    }),
    Shot('activities', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Activities'));
    }),
    Shot('goals', (t) => t.open(find.text('All goals'))),
    Shot('calm', (t) => t.tab(4)),
    Shot('breathe', (t) async {
      await t.tab(4);
      await t.open(find.text('Box breath').first);
      await t.open(find.text('Low').last);
      await t.open(find.text('Begin'));
      for (var i = 0; i < 18; i++) {
        await t.pump(const Duration(seconds: 1));
      }
    }),
    Shot('support_plan', (t) async {
      await t.tab(4);
      await t.open(find.text('My support plan'));
    }),
    Shot('moments', (t) => t.open(find.byTooltip('Moments'))),
    Shot('pin', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Lock with a PIN'));
      await t.open(find.text('4'));
      await t.open(find.text('7'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
