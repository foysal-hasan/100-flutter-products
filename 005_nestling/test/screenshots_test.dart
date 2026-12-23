import 'package:nestling/app.dart';
import 'package:nestling/data/mock_seed.dart';
import 'package:nestling/presentation/widgets/slot_picker.dart';

import 'support/test_app.dart';

Future<void> _catalog(WidgetTester t) =>
    t.open(find.text('Search sofas, oak, linen'));

Future<void> _piece(WidgetTester t, String name) async {
  await _catalog(t);
  await t.enterText(find.byType(TextField), name);
  await settle(t);
  FocusManager.instance.primaryFocus?.unfocus();
  await t.open(find.text(name).last);
}

Future<void> _room(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Living room').hitTestable());
}

Future<void> _checkout(WidgetTester t) async {
  await _room(t);
  await t.open(find.textContaining('Buy, '));
  await t.open(find.text('Plan delivery'));
}

Future<void> _pickSlot(WidgetTester t) => t.open(
  find.descendant(
    of: find.byType(SlotPicker),
    matching: find.textContaining(' to '),
  ),
);

Future<void> _home(WidgetTester t, String row) async {
  await t.tab(3);
  await t.open(find.text(row));
}

void main() => screenTour(
  name: 'nestling',
  seed: mockSeed,
  app: (services) => NestlingApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('discover', (t) async {}),
    Shot('catalog', _catalog),
    Shot('filters', (t) async {
      await _catalog(t);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('furniture', (t) => _piece(t, 'Hollis Sofa')),
    Shot('my_rooms', (t) => t.tab(1)),
    Shot('room_plan', _room),
    Shot('room_conflict', (t) async {
      await _room(t);
      await t.drag(
        find.byKey(const ValueKey('placement_f4-45-235')),
        const Offset(100, -110),
      );
    }),
    Shot('add_piece', (t) async {
      await _room(t);
      await t.open(find.text('Add piece'));
    }),
    Shot('measure_room', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('New room'));
    }),
    Shot('way_in', (t) => _home(t, 'The way in')),
    Shot('samples', (t) async {
      await _home(t, 'Samples');
      await t.open(find.text('Fog').first);
    }),
    Shot('cart', (t) async {
      await _room(t);
      await t.open(find.textContaining('Buy, '));
    }),
    Shot('delivery', _checkout),
    Shot('order_placed', (t) async {
      await _checkout(t);
      await _pickSlot(t);
      await t.open(find.textContaining('Order, '));
    }),
    Shot('home', (t) => t.tab(3)),
    Shot('saved', (t) => _home(t, 'Saved')),
    Shot('orders', (t) => _home(t, 'Orders')),
    Shot('order_detail', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('We come'));
    }),
    Shot('change_date', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('We come'));
      await t.open(find.text('Change date'));
      await _pickSlot(t);
    }),
    Shot('assembly', (t) => _home(t, 'Ladder Bookcase')),
    Shot('missing_part', (t) async {
      await _home(t, 'Ladder Bookcase');
      await t.open(find.text('Something missing?'));
    }),
    Shot('addresses', (t) => _home(t, 'Addresses')),
    Shot('address_form', (t) async {
      await _home(t, 'Addresses');
      await t.open(find.text('Cottage'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').hitTestable())),
    Shot('settings', (t) => _home(t, 'Settings')),
    Shot('discover_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('room_plan_dark', _room, mode: ThemeMode.dark),
  ],
);
