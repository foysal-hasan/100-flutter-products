import 'package:artfolio/app.dart';
import 'package:artfolio/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _artwork(WidgetTester t) async {
  await t.enterText(find.byType(TextField).first, 'idris');
  await settle(t);
  await t.open(find.text('Undertow'));
}

Future<void> _print(WidgetTester t) async {
  await t.enterText(find.byType(TextField).first, 'Greenhouse');
  await settle(t);
  await t.open(find.text('Greenhouse').last);
  await t.open(find.text('Order a print'));
}

Future<void> _exhibition(WidgetTester t) async {
  await t.tab(1);
  await t.open(find.text('Dark Water'));
}

void main() => screenTour(
  name: 'artfolio',
  seed: mockSeed,
  app: (services) => ArtfolioApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_show',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('gallery', (t) async {}),
    Shot('gallery_filters', (t) => t.open(find.byTooltip('Sort and filter'))),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('artwork', _artwork),
    Shot('artwork_details', (t) async {
      await _artwork(t);
      await t.drag(find.byType(ListView).first, const Offset(0, -640));
    }),
    Shot('artist', (t) async {
      await _artwork(t);
      await t.open(find.text('Idris Bello').last);
    }),
    Shot('shows', (t) => t.tab(1)),
    Shot('exhibition', _exhibition),
    Shot('exhibition_work', (t) async {
      await _exhibition(t);
      await t.open(find.byTooltip('Next work'));
      await t.open(find.byTooltip('Next work'));
    }),
    Shot('curate_show', (t) async {
      await t.tab(1);
      await t.open(find.text('Before Coffee'));
      await t.open(find.byTooltip('Edit show'));
    }),
    Shot('challenge', (t) async {
      await t.tab(1);
      await t.open(find.text('Deep Blue'));
    }),
    Shot('studio', (t) => t.tab(2)),
    Shot('variations', (t) async {
      await t.tab(2);
      await t.open(find.text('Variations'));
    }),
    Shot('palettes', (t) async {
      await t.tab(2);
      await t.open(find.text('Palettes'));
      await t.open(find.text('Riso Summer'));
    }),
    Shot('publish', (t) async {
      await t.tab(2);
      await t.open(find.text('Next'));
      await t.enterText(find.byType(TextFormField).first, 'Orchard, late');
    }),
    Shot('print_room', _print),
    Shot('print_checkout', (t) async {
      await _print(t);
      await t.open(find.text('Oak'));
      await t.open(find.textContaining('Continue, '));
    }),
    Shot('print_order', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Print orders'));
      await t.open(find.text('Greenhouse').hitTestable());
    }),
    Shot('collections', (t) => t.tab(3)),
    Shot('liked_works', (t) async {
      await t.tab(3);
      await t.open(find.text('Liked by you'));
    }),
    Shot('collection_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('Night studies'));
    }),
    Shot('profile', (t) => t.tab(4)),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('gallery_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
