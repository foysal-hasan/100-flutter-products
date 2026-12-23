import 'package:posly/app.dart';
import 'package:posly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _fill(WidgetTester t) async {
  await t.open(find.text('Butter croissant'));
  await t.open(find.text('Warmed up'));
  await t.open(find.text('Add  \$3.20'));
  await t.drag(find.byType(GridView), const Offset(0, 900));
  await settle(t);
  await t.open(find.text('Flat white'));
  await t.open(find.text('Large  +\$0.70'));
  await t.open(find.text('Oat milk  +\$0.50'));
  await t.open(find.text('Add  \$5.10'));
  await t.open(find.text('Espresso'));
}

Future<void> _ticket(WidgetTester t) async {
  await _fill(t);
  await t.open(find.text('View ticket'));
}

Future<void> _pay(WidgetTester t) async {
  await _ticket(t);
  await t.open(find.textContaining('Charge'));
}

Future<void> _settings(WidgetTester t) => t.open(find.byTooltip('Settings'));

Future<void> _drawer(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.byTooltip('Cash drawer'));
}

void main() => screenTour(
  name: 'posly',
  seed: mockSeed,
  app: (services) => PoslyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('register', _fill),
    Shot('item_options', (t) async {
      await t.open(find.text('Flat white'));
      await t.open(find.text('Large  +\$0.70'));
      await t.open(find.text('Extra shot  +\$0.80'));
    }),
    Shot('ticket', (t) async {
      await _ticket(t);
      await t.open(find.text('Add customer'));
      await t.open(find.text('Lena Fischer'));
    }),
    Shot('payment', (t) async {
      await _pay(t);
      await t.open(find.text('\$20'));
    }),
    Shot('split_payment', (t) async {
      await _pay(t);
      await t.open(find.text('5'));
      await t.open(find.text('00'));
      await t.open(find.textContaining('and split'));
      await t.open(find.text('Card'));
      await t.open(find.textContaining('10% ·'));
    }),
    Shot('receipt', (t) async {
      await _pay(t);
      await t.open(find.text('\$20'));
      await t.open(find.text('Complete sale'));
    }),
    Shot('open_tickets', (t) => t.open(find.byTooltip('Open tickets'))),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('sales', (t) => t.tab(1)),
    Shot('refund', (t) async {
      await t.tab(1);
      await t.open(find.textContaining(' and ').hitTestable());
      await t.open(find.text('Refund'));
      await t.open(find.text('Select all'));
    }),
    Shot('cash_drawer', _drawer),
    Shot('count_drawer', (t) async {
      await _drawer(t);
      await t.open(find.text('Close drawer'));
      await t.enterText(find.byKey(const ValueKey('count_5000')), '2');
      await t.enterText(find.byKey(const ValueKey('count_2000')), '3');
    }),
    Shot('shift_report', (t) async {
      await _drawer(t);
      await t.open(find.textContaining('short'));
    }),
    Shot('items', (t) => t.tab(2)),
    Shot('edit_item', (t) async {
      await t.tab(2);
      await t.open(find.text('Flat white'));
    }),
    Shot('options', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Options'));
    }),
    Shot('option_group_form', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Options'));
      await t.open(find.text('Milk'));
    }),
    Shot('customers', (t) => t.tab(3)),
    Shot('customer', (t) async {
      await t.tab(3);
      await t.open(find.text('Amira Nasser'));
    }),
    Shot('customer_form', (t) async {
      await t.tab(3);
      await t.open(find.text('Amira Nasser'));
      await t.open(find.byTooltip('Edit customer'));
    }),
    Shot('reports', (t) => t.tab(4)),
    Shot('audit_trail', (t) async {
      await _settings(t);
      await t.open(find.text('Audit trail'));
    }),
    Shot('settings', _settings),
    Shot('register_dark', _fill, mode: ThemeMode.dark),
  ],
);
