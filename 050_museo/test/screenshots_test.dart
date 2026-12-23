import 'package:museo/app.dart';
import 'package:museo/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _work(WidgetTester t, String title) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField), title);
  await settle(t);
  await t.open(find.text(title).last);
}

Future<void> _tour(WidgetTester t) async {
  await t.tab(3);
  await t.open(find.text('One hour, six rooms'));
}

void main() => screenTour(
  name: 'museo',
  seed: mockSeed,
  app: (services) => MuseoApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_route',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('exhibition', (t) => t.open(find.text('Salt and Indigo'))),
    Shot('wall_number', (t) async {
      await t.open(find.text('Enter a wall number'));
      for (final digit in ['5', '0', '1']) {
        await t.tap(find.byKey(ValueKey('key_$digit')));
      }
    }),
    Shot('collection', (t) => t.tab(1)),
    Shot('artwork', (t) => _work(t, 'Noon at the Granary')),
    Shot('read_along', (t) async {
      await _work(t, 'Woman with a Lamp');
      await t.open(find.byTooltip('Play guide'));
      await t.pump(const Duration(seconds: 22));
      await t.open(find.text('Read along'));
    }),
    Shot('zoom', (t) async {
      await _work(t, 'Harbour, First Sun');
      await t.tapAt(const Offset(180, 240));
    }),
    Shot('artist', (t) async {
      await _work(t, 'Pears on a Blue Cloth');
      await t.open(find.text('Mirela Doss, 1931').last);
    }),
    Shot('map', (t) => t.tab(2)),
    Shot('directions', (t) async {
      await _work(t, 'Night Office');
      await t.open(find.text('Room 4'));
    }),
    Shot('tours', (t) => t.tab(3)),
    Shot('tour_detail', _tour),
    Shot('live_tour', (t) async {
      await _tour(t);
      await t.open(find.text('Start tour'));
      await t.open(find.byTooltip('Play guide'));
    }),
    Shot('make_a_tour', (t) async {
      await t.tab(4);
      await t.open(find.text('Empty rooms'));
      await t.open(find.text('Turn into a tour'));
      await t.enterText(find.byType(TextField).first, 'Nobody home');
    }),
    Shot('book_tickets', (t) async {
      await t.open(find.text('Salt and Indigo'));
      await t.open(find.text('Book tickets'));
    }),
    Shot('ticket', (t) => t.open(find.text('Your next visit'))),
    Shot('talks_and_workshops', (t) => t.open(find.text('See all').last)),
    Shot('event', (t) => t.open(find.text('Drawing with the lights low'))),
    Shot('my_museum', (t) => t.tab(4)),
    Shot('passport', (t) async {
      await t.tab(4);
      await t.open(find.text('Passport'));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
