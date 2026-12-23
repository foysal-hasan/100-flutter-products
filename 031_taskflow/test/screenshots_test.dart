import 'package:taskflow/app.dart';
import 'package:taskflow/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'taskflow',
  seed: mockSeed,
  app: (services) => TaskflowApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('quick_add', (t) async {
      await t.open(find.text('Add task'));
      await t.enterText(
        find.byType(TextField),
        'Call Lena tomorrow 14:30 #website @calls !high ~30m',
      );
    }),
    Shot('plan_my_day', (t) => t.open(find.text('Plan my day'))),
    Shot('notifications', (t) => t.open(find.byTooltip('Notifications'))),
    Shot('task_detail', (t) => t.open(find.text('Review homepage wireframes'))),
    Shot('reschedule', (t) async {
      await t.open(find.text('Review homepage wireframes'));
      await t.open(find.text('Reschedule'));
    }),
    Shot('edit_task', (t) async {
      await t.open(find.text('Review homepage wireframes'));
      await t.open(find.byTooltip('Edit task'));
    }),
    Shot('upcoming', (t) => t.tab(1)),
    Shot('calendar', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Month view'));
    }),
    Shot('browse', (t) => t.tab(2)),
    Shot('project', (t) async {
      await t.tab(2);
      await t.open(find.text('Website relaunch'));
    }),
    Shot('edit_project', (t) async {
      await t.tab(2);
      await t.open(find.text('Website relaunch'));
      await t.open(find.byTooltip('Project actions'));
      await t.open(find.text('Edit project'));
    }),
    Shot('search', (t) async {
      await t.tab(2);
      await t.open(find.text('High priority this week'));
    }),
    Shot('filters', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Search tasks'));
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('inbox', (t) async {
      await t.tab(2);
      await t.open(find.text('Inbox'));
    }),
    Shot('labels', (t) async {
      await t.tab(2);
      await t.open(find.text('Manage'));
    }),
    Shot('templates', (t) async {
      await t.tab(2);
      await t.open(find.text('Templates'));
    }),
    Shot('template_preview', (t) async {
      await t.tab(2);
      await t.open(find.text('Templates'));
      await t.open(find.text('Product launch'));
    }),
    Shot('logbook', (t) async {
      await t.tab(2);
      await t.open(find.text('Logbook'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
