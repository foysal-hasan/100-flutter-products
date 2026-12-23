import 'package:parkspot/app.dart';
import 'package:parkspot/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'parkspot',
  seed: mockSeed,
  app: (services) => ParkSpotApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('find', (t) async {}),
    Shot('car_park', (t) => t.open(find.text('Linden Garage'))),
    Shot('park_now', (t) async {
      await t.open(find.text('Northgate Deck'));
      await t.open(find.text('Park now'));
    }),
    Shot('book_ahead', (t) async {
      await t.open(find.text('Harbor Yard'));
      await t.open(find.text('Book ahead'));
    }),
    Shot('parking', (t) => t.tab(1)),
    Shot('live_session', (t) async {
      await t.tab(1);
      await t.open(find.text('Harbor Yard'));
    }),
    Shot('booking', (t) async {
      await t.tab(1);
      await t.open(find.text('Museum Quarter'));
    }),
    Shot('history', (t) => t.tab(2)),
    Shot('insights', (t) async {
      await t.tab(2);
      await t.open(find.text('Insights'));
    }),
    Shot('receipt', (t) async {
      await t.tab(2);
      await t.open(find.text('Harbor Yard'));
    }),
    Shot('wallet', (t) => t.tab(3)),
    Shot('top_up', (t) async {
      await t.tab(3);
      await t.open(find.text('Top up'));
    }),
    Shot('add_card', (t) async {
      await t.tab(3);
      await t.open(find.text('Add card'));
      await t.enterText(find.byType(TextFormField).first, '4000056655665556');
    }),
    Shot('garage', (t) => t.tab(4)),
    Shot('edit_vehicle', (t) async {
      await t.tab(4);
      await t.open(find.text('Workshop van'));
    }),
    Shot('monthly_pass', (t) async {
      await t.open(find.text('Museum Quarter'));
      await t.open(find.textContaining('Monthly pass'));
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('find_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
