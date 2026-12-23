import 'package:stockroom/app.dart';
import 'package:stockroom/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _item(WidgetTester t, String name) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).first, name);
  await settle(t);
  await t.open(find.widgetWithText(InkWell, name));
}

Future<void> _settings(WidgetTester t) => t.open(find.byTooltip('Settings'));

Future<void> _order(WidgetTester t, String number) async {
  await t.tab(2);
  await t.open(find.text(number));
}

void main() => screenTour(
  name: 'stockroom',
  seed: mockSeed,
  app: (services) => StockroomApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('overview', (t) async {}),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('stock', (t) => t.tab(1)),
    Shot('stock_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('item', (t) => _item(t, 'Cordless drill 18V')),
    Shot('shelf_label', (t) async {
      await _item(t, 'Cordless drill 18V');
      await t.open(find.byTooltip('Shelf label'));
    }),
    Shot('edit_item', (t) async {
      await _item(t, 'Cordless drill 18V');
      await t.open(find.byTooltip('Edit item'));
    }),
    Shot('transfer', (t) async {
      await _item(t, 'LED bulb E27 9W');
      await t.open(find.text('Transfer'));
      await t.enterText(find.byType(TextFormField).first, '12');
      await t.open(find.text('To'));
      await t.open(find.text('Service van 2 (0)').last);
    }),
    Shot('orders', (t) => t.tab(2)),
    Shot('order', (t) => _order(t, 'PO-1043')),
    Shot('receive_goods', (t) async {
      await _order(t, 'PO-1043');
      await t.open(find.text('Receive goods'));
    }),
    Shot('reorder', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('items to reorder').hitTestable());
    }),
    Shot('new_order', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('items to reorder').hitTestable());
      await t.open(find.text('Create order'));
    }),
    Shot('supplier', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Suppliers'));
      await t.open(find.text('Lumen Electrical'));
    }),
    Shot('supplier_form', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Suppliers'));
      await t.open(find.text('Lumen Electrical'));
      await t.open(find.byTooltip('Edit supplier'));
    }),
    Shot('counts', (t) => t.open(find.text('Count'))),
    Shot('count_in_progress', (t) async {
      await t.open(find.text('Count'));
      await t.open(find.textContaining('SC-1014'));
    }),
    Shot('count_review', (t) async {
      await t.open(find.text('Count'));
      await t.open(find.textContaining('SC-1013'));
    }),
    Shot('movements', (t) => t.tab(3)),
    Shot('movement', (t) async {
      await t.tab(3);
      await t.open(find.text('LED bulb E27 9W'));
    }),
    Shot('reports', (t) => t.tab(4)),
    Shot('location', (t) => t.open(find.text('Service van 2'))),
    Shot('locations', (t) async {
      await _settings(t);
      await t.open(find.text('Locations'));
    }),
    Shot('audit_trail', (t) async {
      await _settings(t);
      await t.open(find.text('Audit trail'));
    }),
    Shot('settings', _settings),
    Shot('overview_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
