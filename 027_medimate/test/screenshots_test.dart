import 'package:medimate/app.dart';
import 'package:medimate/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'medimate',
  seed: mockSeed,
  app: (services) => MediMateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {
      for (final name in ['Thyrolin', 'Omelia', 'Glucoran']) {
        await t.open(find.byTooltip('Take $name'));
      }
      await t.pump(const Duration(seconds: 5));
      await t.drag(find.byType(ListView).first, const Offset(0, 2000));
    }),
    Shot('dose', (t) => t.open(find.textContaining('Cardivex 10'))),
    Shot('skip_dose', (t) async {
      await t.open(find.textContaining('Cardivex 10'));
      await t.open(find.text('Skip'));
      await t.open(find.text('Felt unwell'));
    }),
    Shot('as_needed', (t) => t.open(find.text('Log'))),
    Shot('switch_person', (t) => t.open(find.text('Alex'))),
    Shot('cabinet', (t) => t.tab(1)),
    Shot('medication', (t) async {
      await t.tab(1);
      await t.open(find.textContaining('Glucoran'));
    }),
    Shot('refill', (t) async {
      await t.tab(1);
      await t.open(find.text('Refill'));
    }),
    Shot('new_medication', (t) async {
      await t.tab(1);
      await t.open(find.text('Add'));
      await t.open(find.text('Certain days'));
    }),
    Shot('history', (t) => t.tab(2)),
    Shot('day', (t) async {
      await t.open(find.byTooltip('Alerts'));
      await t.open(find.textContaining('not recorded'));
    }),
    Shot('visit_summary', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Summary for a visit'));
    }),
    Shot('health', (t) => t.tab(3)),
    Shot('blood_pressure', (t) async {
      await t.tab(3);
      await t.open(find.text('Blood pressure'));
    }),
    Shot('visit', (t) async {
      await t.tab(3);
      await t.open(find.text('Cardiology check-up'));
    }),
    Shot('doctor', (t) async {
      await t.tab(3);
      await t.open(find.text('Dr. Erik Lindqvist'));
    }),
    Shot('edit_contact', (t) async {
      await t.tab(3);
      await t.open(find.text('Dr. Erik Lindqvist'));
      await t.open(find.byTooltip('Edit contact'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('people', (t) async {
      await t.open(find.text('Alex'));
      await t.open(find.text('Manage people'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
