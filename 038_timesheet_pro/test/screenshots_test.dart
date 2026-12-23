import 'package:timesheet_pro/app.dart';
import 'package:timesheet_pro/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _startTimer(WidgetTester t) async {
  await t.open(find.text('With a note'));
  await t.enterText(
    find.byKey(const ValueKey('timer_note')),
    'Checkout error states',
  );
  await t.open(find.widgetWithText(ChoiceChip, 'Loyalty app'));
  await t.open(find.text('Mobile'));
}

void main() => screenTour(
  name: 'timesheet_pro',
  seed: mockSeed,
  app: (services) => TimesheetProApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('timer', (t) async {}),
    Shot('start_timer', _startTimer),
    Shot('timer_running', (t) async {
      await _startTimer(t);
      await t.open(find.text('Start'));
      await t.drag(find.text('Start tracking'), const Offset(0, 400));
    }),
    Shot('timesheet', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Previous week'));
    }),
    Shot('timesheet_day', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Previous week'));
      await t.open(find.text('2:40'));
    }),
    Shot('reports', (t) async {
      await t.tab(2);
      await t.tap(find.byTooltip('Earlier'));
    }),
    Shot('invoices', (t) => t.tab(3)),
    Shot('new_invoice', (t) async {
      await t.tab(3);
      await t.open(find.widgetWithText(ListTile, 'Bean Theory'));
    }),
    Shot('invoice', (t) async {
      await t.tab(3);
      await t.open(find.widgetWithText(ListTile, 'Northwind Studio').last);
    }),
    Shot('projects', (t) => t.tab(4)),
    Shot('project', (t) async {
      await t.tab(4);
      await t.open(find.text('Loyalty app'));
    }),
    Shot('edit_project', (t) async {
      await t.tab(4);
      await t.open(find.text('Harbour website'));
      await t.open(find.byTooltip('Edit project'));
    }),
    Shot('client', (t) async {
      await t.tab(4);
      await t.open(find.text('Clients'));
      await t.open(find.text('Harbour Lane'));
    }),
    Shot('edit_client', (t) async {
      await t.tab(4);
      await t.open(find.text('Clients'));
      await t.open(find.text('Harbour Lane'));
      await t.open(find.byTooltip('Edit client'));
    }),
    Shot('entries', (t) => t.open(find.byTooltip('All entries'))),
    Shot('edit_entry', (t) async {
      await t.open(find.byTooltip('All entries'));
      await t.open(find.byTooltip('Add manual entry'));
      await t.open(find.byType(DropdownButtonFormField<String>));
      await t.open(find.text('Data audit').last);
      await t.open(find.text('Analysis'));
      await t.enterText(find.byKey(const ValueKey('note')), 'Route samples');
    }),
    Shot('expenses', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Expenses'));
    }),
    Shot('edit_expense', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Expenses'));
      await t.open(find.text('Test devices, two weeks'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('timer_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
