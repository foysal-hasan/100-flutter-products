import 'package:velour/app.dart';
import 'package:velour/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _garment(WidgetTester t, String name) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).hitTestable(), name);
  await settle(t);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.open(find.text(name).last);
}

Future<void> _bag(WidgetTester t) async {
  await _garment(t, 'Ribbed Rollneck');
  await t.open(find.text('M'));
  await t.open(find.text('Add to bag'));
  await t.open(find.text('View bag'));
}

Future<void> _file(WidgetTester t, String row) async {
  await t.tab(4);
  await t.open(find.text(row));
}

void main() => screenTour(
  name: 'velour',
  seed: mockSeed,
  app: (services) => VelourApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('lookbook', (t) async {}),
    Shot('shop', (t) => t.tab(1)),
    Shot('filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('garment', (t) => _garment(t, 'Atelier Trench')),
    Shot('measurements', (t) => _file(t, 'Measurements')),
    Shot('week_plan', (t) => t.tab(2)),
    Shot('looks', (t) async {
      await t.tab(2);
      await t.open(find.text('Looks'));
    }),
    Shot('look', (t) async {
      await t.tab(2);
      await t.open(find.text('Looks'));
      await t.open(find.text('Opening night').hitTestable());
    }),
    Shot('look_editor', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('New look'));
      await t.open(find.text('Dress').last);
      await t.open(find.text('Day Dress').first);
      await t.drag(
        find.byType(Scrollable).hitTestable().first,
        const Offset(0, 600),
      );
    }),
    Shot('piece_picker', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('New look'));
      await t.open(find.text('Shoes').last);
    }),
    Shot('wardrobe', (t) async {
      await t.tab(2);
      await t.open(find.text('Pieces'));
    }),
    Shot('wardrobe_piece', (t) async {
      await t.tab(2);
      await t.open(find.text('Pieces'));
      await t.open(find.text('Heeled Ankle Boot'));
    }),
    Shot('bag', _bag),
    Shot('checkout', (t) async {
      await _bag(t);
      await t.open(find.text('Checkout'));
    }),
    Shot('order_placed', (t) async {
      await _bag(t);
      await t.open(find.text('Checkout'));
      await t.open(find.textContaining('Place order'));
    }),
    Shot('client_file', (t) => t.tab(4)),
    Shot('saved_pieces', (t) => _file(t, 'Saved pieces')),
    Shot('orders', (t) => _file(t, 'Orders and trials')),
    Shot('trial_box', (t) => _file(t, 'Your trial box is waiting')),
    Shot('trial_decision', (t) async {
      await _file(t, 'Your trial box is waiting');
      await t.open(find.text('Decide what stays'));
      await t.open(find.text('Send back').last);
    }),
    Shot('styling', (t) => _file(t, 'Styling appointments')),
    Shot('booking', (t) async {
      await _file(t, 'Styling appointments');
      await t.open(find.text('Book an appointment'));
    }),
    Shot('appointment', (t) async {
      await _file(t, 'Styling appointments');
      await t.open(find.textContaining('Occasion look with'));
    }),
    Shot('addresses', (t) => _file(t, 'Addresses')),
    Shot('address_form', (t) async {
      await _file(t, 'Addresses');
      await t.open(find.text('Office'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').hitTestable())),
    Shot('settings', (t) => _file(t, 'Settings')),
    Shot('lookbook_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('week_plan_dark', (t) => t.tab(2), mode: ThemeMode.dark),
  ],
);
