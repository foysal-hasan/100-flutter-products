import 'package:focusdial/app.dart';
import 'package:focusdial/data/mock_seed.dart';

import 'support/test_app.dart';

/// Moves the timer's clock ahead of the real one.
Duration _ahead = Duration.zero;

Future<void> _pass(WidgetTester t, Duration time) async {
  _ahead += time;
  await t.pump(const Duration(seconds: 1));
  await settle(t);
}

Future<void> _skipIntro(WidgetTester t) => t.open(find.text('Skip'));

Future<void> _start(WidgetTester t) async {
  await t.open(find.text('Link a task'));
  await t.open(find.text('Write thesis introduction').last);
  await t.open(find.text('Start'));
  await _pass(t, const Duration(minutes: 8, seconds: 20));
}

void main() => screenTour(
  name: 'focusdial',
  seed: mockSeed,
  app: (services) {
    _ahead = Duration.zero;
    return FocusdialApp(
      services: services,
      clock: () => DateTime.now().add(_ahead),
    );
  },
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('timer', (t) async {}),
    Shot('timer_running', _start),
    Shot('focus_mode', (t) async {
      await _start(t);
      await t.open(find.byTooltip('Full screen'));
    }),
    Shot('session_review', (t) async {
      await _start(t);
      await _pass(t, const Duration(minutes: 17));
    }),
    Shot('breathe', (t) async {
      await _start(t);
      await _pass(t, const Duration(minutes: 17));
      await t.open(find.text('Not now'));
      await t.open(find.text('Breathe for a minute'));
      await t.pump(const Duration(seconds: 3));
    }),
    Shot('plan', (t) => t.tab(1)),
    Shot('book_time', (t) async {
      await t.tab(1);
      await t.open(find.text('Study linear algebra'));
    }),
    Shot('tasks', (t) => t.tab(2)),
    Shot('task', (t) async {
      await t.tab(2);
      await t.open(find.text('Study linear algebra'));
    }),
    Shot('edit_task', (t) async {
      await t.tab(2);
      await t.open(find.text('Study linear algebra'));
      await t.open(find.byTooltip('Edit task'));
    }),
    Shot('project', (t) async {
      await t.tab(2);
      await t.open(find.text('Thesis').first);
    }),
    Shot('edit_project', (t) async {
      await t.tab(2);
      await t.open(find.text('Thesis').first);
      await t.open(find.byTooltip('Edit project'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('insights_patterns', (t) async {
      await t.tab(3);
      await t.drag(find.text('Goal streak'), const Offset(0, -620));
    }),
    Shot('history', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('History'));
    }),
    Shot('session', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('History'));
      await t.open(find.textContaining('distraction'));
    }),
    Shot('milestones', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Milestones'));
    }),
    Shot('rhythms', (t) => t.open(find.byTooltip('Manage rhythms'))),
    Shot('edit_rhythm', (t) async {
      await t.open(find.byTooltip('Manage rhythms'));
      await t.open(find.text('Deep work'));
    }),
    Shot('settings', (t) async {
      await _skipIntro(t);
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('timer_light', (t) async {}, mode: ThemeMode.light),
  ],
);
