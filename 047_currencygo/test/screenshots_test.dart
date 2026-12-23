import 'package:currencygo/app.dart';
import 'package:currencygo/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _trip(WidgetTester t) async {
  await t.tab(2);
  await t.open(find.text('Japan in winter'));
}

Future<void> _rate(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Japanese Yen'));
}

void main() => screenTour(
  name: 'currencygo',
  seed: mockSeed,
  app: (services) => CurrencyGoApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_fees',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('convert', (t) async {}),
    Shot('calculator_with_fees', (t) async {
      for (final key in ['÷', '3', '+', '8']) {
        await t.tap(find.byKey(ValueKey('key_$key')));
      }
      await t.open(find.textContaining('Fees:'));
    }),
    Shot('currency_picker', (t) => t.open(find.text('USD'))),
    Shot('best_way_to_pay', (t) => t.open(find.text('Best way to pay'))),
    Shot('edit_card', (t) async {
      await t.open(find.text('Best way to pay'));
      await t.open(find.text('Everyday credit'));
    }),
    Shot('save_conversion', (t) => t.open(find.text('Save'))),
    Shot(
      'saved_conversions',
      (t) => t.open(find.byTooltip('Saved conversions')),
    ),
    Shot('rates', (t) => t.tab(1)),
    Shot('rate_detail', _rate),
    Shot('cheat_sheet', (t) async {
      await _rate(t);
      await t.open(find.text('Cheat sheet'));
    }),
    Shot('trips', (t) => t.tab(2)),
    Shot('trip_detail', _trip),
    Shot('new_trip', (t) async {
      await t.tab(2);
      await t.open(find.text('New trip'));
    }),
    Shot('add_spend', (t) async {
      await _trip(t);
      await t.open(find.text('Add spend'));
      await t.enterText(find.byType(TextField).first, '4800');
    }),
    Shot('all_spends', (t) async {
      await _trip(t);
      await t.open(find.textContaining('See all'));
    }),
    Shot('cash_on_hand', (t) async {
      await _trip(t);
      await t.open(find.text('Cash on hand'));
    }),
    Shot('alerts', (t) => t.tab(3)),
    Shot('new_alert', (t) async {
      await t.tab(3);
      await t.open(find.text('New alert'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('convert_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
