import 'package:showtime/app.dart';
import 'package:showtime/data/mock_seed.dart';

import 'support/test_app.dart';

Finder _keyed(String prefix) => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith(prefix),
);

Future<void> _showtimes(WidgetTester t) async {
  await t.open(find.text('Get tickets'));
  final tomorrow = DateTime.now().add(const Duration(days: 1)).day;
  await t.tap(find.text('$tomorrow'));
  await settle(t);
}

Future<void> _seats(WidgetTester t) async {
  await _showtimes(t);
  await t.open(_keyed('screening-'));
  await t.open(find.byKey(const ValueKey('best_3')));
  await t.drag(find.byType(Scrollable).first, const Offset(0, 600));
}

Future<void> _order(WidgetTester t) async {
  await _seats(t);
  await t.open(find.textContaining('Continue with'));
}

Future<void> _checkout(WidgetTester t) async {
  await _order(t);
  await t.open(find.byTooltip('Increase').hitTestable().last);
  await t.open(find.textContaining('Review order'));
}

void main() => screenTour(
  name: 'showtime',
  seed: mockSeed,
  app: (services) => ShowtimeApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_seats', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('tonight', (t) async {}),
    Shot('tonight_programme', (t) async {
      await t.drag(find.byType(ListView).first, const Offset(0, -480));
    }),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('films', (t) => t.tab(1)),
    Shot('film_detail', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, 'Parallax');
      await settle(t);
      await t.open(find.text('PARALLAX CITY').last);
    }),
    Shot('person', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, 'Parallax');
      await settle(t);
      await t.open(find.text('PARALLAX CITY').last);
      await t.open(find.text('Noor Castellan'));
    }),
    Shot('reviews', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, 'Parallax');
      await settle(t);
      await t.open(find.text('PARALLAX CITY').last);
      await t.open(find.text('See all'));
    }),
    Shot('showtimes', _showtimes),
    Shot('seats', _seats),
    Shot('order', _order),
    Shot('checkout', _checkout),
    Shot('booked', (t) async {
      await _checkout(t);
      await t.open(find.textContaining(r'Pay $'));
    }),
    Shot('cinemas', (t) => t.tab(2)),
    Shot('cinema_detail', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('12 Quay Street'));
    }),
    Shot('tickets', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('Past'));
    }),
    Shot('year_in_film', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Your year in film'));
    }),
    Shot('review_form', (t) async {
      await t.open(find.byTooltip('Inbox'));
      await t.open(find.textContaining('How was Whisper House'));
      await t.tap(find.byIcon(Icons.star_outline_rounded).at(3));
    }),
    Shot('rewards', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('payment_cards', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Payment cards'));
    }),
    Shot('tonight_light', (t) async {}, mode: ThemeMode.light),
  ],
);
