import 'package:staffly/app.dart';
import 'package:staffly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _settings(WidgetTester t) => t.open(find.byTooltip('Settings'));

Future<void> _asHr(WidgetTester t) async {
  await _settings(t);
  await t.open(find.text('Working as'));
  await t.open(find.text('HR admin'));
  await t.pageBack();
  await settle(t);
}

Future<void> _person(WidgetTester t, String name) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).first, name);
  await settle(t);
  await t.open(find.widgetWithText(InkWell, name));
}

void main() => screenTour(
  name: 'staffly',
  seed: mockSeed,
  app: (services) => StafflyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('clock_out', (t) async {
      await t.open(find.text('Clock out'));
      await t.open(find.text('None'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('people', (t) => t.tab(1)),
    Shot('employee', (t) => _person(t, 'Rafael Couto')),
    Shot('organisation', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Organisation chart'));
    }),
    Shot('department', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Departments'));
      await t.open(find.text('Engineering'));
    }),
    Shot('leave', (t) => t.tab(2)),
    Shot('request_leave', (t) async {
      await t.tab(2);
      await t.open(find.text('Request leave'));
    }),
    Shot('requests', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Requests to decide'));
    }),
    Shot('leave_request', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Requests to decide'));
      await t.open(find.text('Rafael Couto'));
    }),
    Shot('team_calendar', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Team calendar'));
    }),
    Shot('time', (t) => t.tab(3)),
    Shot('add_time', (t) async {
      await t.tab(3);
      await t.open(find.text('Entry'));
    }),
    Shot('timesheet', (t) async {
      await _person(t, 'Rafael Couto');
      await t.open(find.text('Open timesheet'));
    }),
    Shot('who_is_in', (t) async {
      final header = find.widgetWithText(SectionHeader, 'Who is in');
      await t.open(header);
      await t.open(find.descendant(of: header, matching: find.byType(InkWell)));
    }),
    Shot('news', (t) async {
      await _settings(t);
      await t.open(find.text('News'));
      await t.open(find.text('Office closed between the holidays'));
    }),
    Shot('news_form', (t) async {
      await _asHr(t);
      await _settings(t);
      await t.open(find.text('News'));
      await t.open(find.text('Office closed between the holidays'));
      await t.open(find.byTooltip('Edit news'));
    }),
    Shot('holidays', (t) async {
      await _settings(t);
      await t.open(find.text('Public holidays'));
    }),
    Shot('onboarding_checklist', (t) async {
      await _asHr(t);
      await _settings(t);
      await t.open(find.text('Onboarding'));
      await t.open(find.text('Owen Blyth'));
    }),
    Shot('new_employee', (t) async {
      await _asHr(t);
      await t.tab(1);
      await t.open(find.text('Add'));
    }),
    Shot('reports', (t) async {
      await _asHr(t);
      await t.tab(4);
    }),
    Shot('audit_trail', (t) async {
      await _settings(t);
      await t.open(find.text('Audit trail'));
    }),
    Shot('settings', _settings),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
