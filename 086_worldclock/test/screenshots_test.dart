import 'package:worldclock/app.dart';
import 'package:worldclock/data/mock_seed.dart';

import 'support/test_app.dart';

/// Lets real time pass, because timers compare wall-clock instants.
Future<void> _wait(WidgetTester t, int milliseconds) => t.runAsync(
  () => Future<void>.delayed(Duration(milliseconds: milliseconds)),
);

void main() => screenTour(
  name: 'worldclock',
  seed: mockSeed,
  app: (services) => WorldClockApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('clocks', (t) async {}),
    Shot('day_and_night', (t) => t.open(find.textContaining(':').first)),
    Shot('city_detail', (t) => t.open(find.text('New York'))),
    Shot('add_city', (t) async {
      await t.open(find.byTooltip('Add city'));
      await t.enterText(find.byType(TextField), 'an');
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('meetings', (t) => t.tab(1)),
    Shot('meeting_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Weekly product sync'));
    }),
    Shot('find_a_time', (t) async {
      await t.tab(2);
      await t.open(find.text('Leonie Vogt'));
      await t.open(find.textContaining('Plan a meeting'));
      await t.enterText(find.byType(TextFormField).first, 'Release review');
    }),
    Shot('invite_people', (t) async {
      await t.tab(2);
      await t.open(find.text('Leonie Vogt'));
      await t.open(find.textContaining('Plan a meeting'));
      await t.open(find.text('People'));
      await t.open(find.text('Imogen Hartley'));
      await t.open(find.text('Marcus Reyes'));
    }),
    Shot('team', (t) => t.tab(2)),
    Shot('person_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Haruka Endo'));
    }),
    Shot('edit_person', (t) async {
      await t.tab(2);
      await t.open(find.text('Callum Doyle'));
      await t.open(find.byTooltip('Edit person'));
    }),
    Shot('alarms', (t) => t.tab(3)),
    Shot('edit_alarm', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('New York standup'));
    }),
    Shot('tools', (t) => t.tab(4)),
    Shot('timers', (t) async {
      await t.tab(4);
      await t.open(find.text('Timers'));
      for (final name in ['Green tea', 'Focus block']) {
        await t.open(find.byTooltip('Start $name'));
      }
      await t.drag(find.byType(ListView).first, const Offset(0, 900));
    }),
    Shot('timer_ringing', (t) async {
      await t.tab(4);
      await t.open(find.text('Timers'));
      await t.open(find.byTooltip('New timer'));
      final wheels = find.byType(ListWheelScrollView);
      await t.drag(wheels.at(2), const Offset(0, -100));
      await settle(t);
      await t.drag(wheels.at(1), const Offset(0, 320));
      await settle(t);
      await t.enterText(find.byType(TextField), 'Pour-over coffee');
      await t.open(find.text('Start timer'));
      await _wait(t, 4000);
      await settle(t);
    }),
    Shot('stopwatch', (t) async {
      await t.tab(4);
      await t.open(find.text('Stopwatch'));
      await t.open(find.text('Start'));
      for (final lap in [1240, 980, 1410, 1130]) {
        await _wait(t, lap);
        await t.tap(find.text('Lap'));
        await t.pump();
      }
      await _wait(t, 600);
    }),
    Shot('stopwatch_run', (t) async {
      await t.tab(4);
      await t.open(find.text('400 m repeats'));
    }),
    Shot('time_converter', (t) async {
      await t.tab(4);
      await t.open(find.text('Time converter'));
    }),
    Shot('clock_changes', (t) async {
      await t.tab(4);
      await t.open(find.text('Clock changes'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('clocks_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
