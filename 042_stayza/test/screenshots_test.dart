import 'package:stayza/app.dart';
import 'package:stayza/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _listing(WidgetTester t) =>
    t.open(find.text('Glass cabin above the fjord'));

Future<void> _checkout(WidgetTester t) async {
  await _listing(t);
  await t.open(find.text('Choose dates'));
  await t.open(find.text('Use dates'));
}

void main() => screenTour(
  name: 'stayza',
  seed: mockSeed,
  app: (services) => StayzaApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_homes',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('explore', (t) async {}),
    Shot('search', (t) => t.open(find.text('Anywhere'))),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('listing', _listing),
    Shot('photo_tour', (t) async {
      await _listing(t);
      await t.open(find.bySemanticsLabel('Photos, Living room'));
    }),
    Shot('reviews', (t) async {
      await _listing(t);
      await t.open(find.text('See all'));
    }),
    Shot('host', (t) async {
      await _listing(t);
      await t.open(find.text('Hosted by Ingrid Moe'));
    }),
    Shot('calendar', (t) async {
      await _listing(t);
      await t.open(find.text('Choose dates'));
    }),
    Shot('checkout', _checkout),
    Shot('confirmed', (t) async {
      await _checkout(t);
      await t.open(find.textContaining(r'Pay $'));
    }),
    Shot('wishlists', (t) => t.tab(1)),
    Shot('wishlist', (t) async {
      await t.tab(1);
      await t.open(find.text('Water views'));
    }),
    Shot('trips', (t) => t.tab(2)),
    Shot('trip', (t) async {
      await t.tab(2);
      await t.open(find.text('Asheville'));
    }),
    Shot('change_dates', (t) async {
      await t.tab(2);
      await t.open(find.text('Bled'));
      await t.open(find.text('Change dates'));
      await t.open(find.text('Pick new dates'));
      final now = DateTime.now();
      for (final ahead in [22, 26]) {
        final day = DateTime(now.year, now.month, now.day + ahead);
        await t.open(find.bySemanticsLabel(Fmt.date(day)));
      }
      await t.open(find.text('Use dates'));
    }),
    Shot('cancel_stay', (t) async {
      await t.tab(2);
      await t.open(find.text('Bled'));
      await t.open(find.text('Cancel stay'));
    }),
    Shot('write_review', (t) async {
      await t.tab(2);
      await t.open(find.text('Porto'));
      await t.open(find.text('Write a review'));
      await t.tap(find.byIcon(Icons.star_outline_rounded).last);
    }),
    Shot('messages', (t) => t.tab(3)),
    Shot('chat', (t) async {
      await t.tab(3);
      await t.open(find.text('Cole Bennett'));
      await t.open(find.text('When can I check in?'));
    }),
    Shot('notifications', (t) => t.open(find.byTooltip('Notifications'))),
    Shot('settings', (t) => t.open(find.byTooltip('Account and settings'))),
    Shot('explore_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
