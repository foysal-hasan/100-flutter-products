import 'package:tablevine/app.dart';
import 'package:tablevine/data/mock_seed.dart';
import 'package:tablevine/domain/clock.dart';
import 'package:tablevine/presentation/widgets/slot_chips.dart';

import 'support/test_app.dart';

Future<void> _choose(WidgetTester t) async {
  await t.open(find.text('Casa Peral'));
  await t.open(find.textContaining('Reserve, tables from'));
  await t.open(find.text('17').first);
  await t.open(
    find
        .descendant(
          of: find.byType(SlotChips).last,
          matching: find.byType(InkWell),
        )
        .last,
  );
}

void main() {
  Clock.now = () => DateTime(2026, 12, 16, 15);
  screenTour(
    name: 'tablevine',
    seed: mockSeed,
    app: (services) => TableVineApp(services: services),
    shots: [
      Shot('onboarding', (t) async {}, signedIn: false),
      Shot(
        'onboarding_alerts',
        (t) => t.open(find.text('Continue')),
        signedIn: false,
      ),
      Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
      Shot('sign_up', (t) async {
        await t.open(find.text('Skip'));
        await t.open(find.textContaining('Create an account'));
      }, signedIn: false),
      Shot('explore', (t) async {}),
      Shot('restaurants', (t) async {
        await t.scrollUntilVisible(
          find.text('The Salt Room'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await t.ensureVisible(find.text('The Salt Room'));
      }),
      Shot('search_table', (t) => t.open(find.text('2 guests'))),
      Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
      Shot('restaurant', (t) => t.open(find.text('Osteria Filo').last)),
      Shot('restaurant_menu', (t) async {
        await t.open(find.text('Osteria Filo').last);
        await t.scrollUntilVisible(
          find.text('What guests say'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
      }),
      Shot('choose_time', (t) async {
        await t.open(find.text('Casa Peral'));
        await t.open(find.textContaining('Reserve, tables from'));
      }),
      Shot('booking_details', (t) async {
        await _choose(t);
        await t.open(find.text('Choose'));
        await t.open(find.text('Marco Ferri'));
        await t.open(find.text('Done'));
      }),
      Shot('booking_confirmed', (t) async {
        await _choose(t);
        await t.open(find.text('Confirm booking'));
      }),
      Shot('evenings', (t) => t.tab(1)),
      Shot('evening', (t) async {
        await t.tab(1);
        await t.open(find.text('Pasta by hand'));
      }),
      Shot('bookings', (t) => t.tab(2)),
      Shot('booking', (t) async {
        await t.tab(2);
        await t.open(find.text('Osteria Filo'));
      }),
      Shot('alerts', (t) async {
        await t.tab(2);
        await t.open(find.text('Table alerts'));
      }),
      Shot('wish_list', (t) => t.tab(3)),
      Shot('profile', (t) => t.tab(4)),
      Shot('diary', (t) async {
        await t.tab(4);
        await t.open(find.text('Dining diary'));
      }),
      Shot('diary_entry', (t) async {
        await t.tab(4);
        await t.open(find.text('Dining diary'));
        await t.open(find.text('Petit Orage').first);
      }),
      Shot('guests', (t) async {
        await t.tab(4);
        await t.open(find.text('Good company'));
      }),
      Shot('guest_form', (t) async {
        await t.tab(4);
        await t.open(find.text('Good company'));
        await t.open(find.text('Theo Lindholm'));
      }),
      Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
      Shot('settings', (t) async {
        await t.tab(4);
        await t.open(find.byTooltip('Settings'));
      }),
      Shot('explore_dark', (t) async {}, mode: ThemeMode.dark),
    ],
  );
}
