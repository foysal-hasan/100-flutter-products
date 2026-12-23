import 'package:classmate/app.dart';
import 'package:classmate/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _course(WidgetTester t) async {
  await t.tab(3);
  await t.open(find.text('Calculus II'));
}

void main() => screenTour(
  name: 'classmate',
  seed: mockSeed,
  app: (services) => ClassmateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('timetable_day', (t) => t.tab(1)),
    Shot('timetable_week', (t) async {
      await t.tab(1);
      await t.open(find.text('Week'));
    }),
    Shot('course', (t) async {
      await t.tab(1);
      await t.open(find.text('Week'));
      await t.open(find.textContaining('PHYS').last);
    }),
    Shot('new_course', (t) async {
      await t.tab(1);
      await t.open(find.text('Course'));
    }),
    Shot('tasks', (t) => t.tab(2)),
    Shot('task', (t) async {
      await t.tab(2);
      await t.open(find.text('Pendulum lab report'));
    }),
    Shot('new_task', (t) async {
      await t.tab(2);
      await t.open(find.text('Task'));
    }),
    Shot('exams', (t) => t.open(find.text('See all'))),
    Shot('exam_plan', (t) async {
      await t.open(find.text('See all'));
      await t.open(find.text('Mechanics midterm'));
    }),
    Shot('exam_form', (t) async {
      await t.open(find.text('See all'));
      await t.open(find.text('Mechanics midterm'));
      await t.open(find.byTooltip('Edit exam'));
    }),
    Shot('grades', (t) => t.tab(3)),
    Shot('gradebook', _course),
    Shot('new_mark', (t) async {
      await _course(t);
      await t.open(find.text('Mark'));
    }),
    Shot('attendance', (t) async {
      await t.open(find.byTooltip('Inbox'));
      await t.open(find.textContaining('attendance is'));
    }),
    Shot('study', (t) => t.tab(4)),
    Shot('focus', (t) async {
      await t.tab(4);
      await t.open(find.text('Focus'));
      await t.open(find.text('Start'));
    }),
    Shot('calendar', (t) => t.open(find.byTooltip('Calendar'))),
    Shot('terms', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Terms'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
