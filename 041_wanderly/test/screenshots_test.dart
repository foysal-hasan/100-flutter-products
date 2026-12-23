import 'package:wanderly/app.dart';
import 'package:wanderly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openKyoto(WidgetTester t) => t.open(find.text('Spring in Kyoto'));

Future<void> _openShortcut(WidgetTester t, String label) async {
  await _openKyoto(t);
  await t.scrollUntilVisible(
    find.text(label),
    120,
    scrollable: find
        .byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
        )
        .hitTestable()
        .first,
  );
  await t.open(find.text(label));
}

void main() => screenTour(
  name: 'wanderly',
  seed: mockSeed,
  app: (services) => WanderlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_split',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('trips', (t) async {}),
    Shot('trip_detail', (t) async {
      await _openKyoto(t);
      final day = DateTime.now().add(const Duration(days: 13)).day;
      await t.tap(find.text('$day'));
    }),
    Shot('activity', (t) async {
      await _openKyoto(t);
      await t.open(find.text('Welcome dinner'));
    }),
    Shot('add_activity', (t) async {
      await _openKyoto(t);
      await t.open(find.text('Add activity'));
    }),
    Shot('trip_packing', (t) => _openShortcut(t, 'Packing')),
    Shot('travellers', (t) => _openShortcut(t, 'Travellers')),
    Shot('journal', (t) async {
      await t.open(find.text('Reykjavik lights'));
      await t.scrollUntilVisible(
        find.text('Journal'),
        120,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.right,
            )
            .hitTestable()
            .first,
      );
      await t.open(find.text('Journal'));
    }),
    Shot('new_trip', (t) => t.open(find.text('Plan a trip'))),
    Shot('explore', (t) => t.tab(1)),
    Shot('explore_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('destination', (t) async {
      await t.tab(1);
      await t.open(find.text('Kyoto, Japan'));
    }),
    Shot('bookings', (t) => t.tab(2)),
    Shot('booking', (t) async {
      await t.tab(2);
      await t.open(find.text('Willow House'));
    }),
    Shot('edit_booking', (t) async {
      await t.tab(2);
      await t.open(find.text('Willow House'));
      await t.open(find.byTooltip('Edit booking'));
    }),
    Shot('spending', (t) => t.tab(3)),
    Shot('all_expenses', (t) async {
      await t.tab(3);
      await t.open(find.text('See all'));
    }),
    Shot('add_expense', (t) async {
      await t.tab(3);
      await t.open(find.text('Add expense'));
      await t.enterText(find.byKey(const ValueKey('expenseAmount')), '96');
      await t.enterText(find.byKey(const ValueKey('expenseTitle')), 'Dinner');
    }),
    Shot('insights', (t) => t.open(find.text('Travel insights'))),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('trips_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
