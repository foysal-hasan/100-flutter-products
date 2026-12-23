import 'package:salonly/app.dart';
import 'package:salonly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _desk(WidgetTester t) async {
  await t.open(find.byTooltip('Settings'));
  await t.open(find.text('Front desk'));
}

Future<void> _pickTime(WidgetTester t) async {
  await t.open(find.text('Full menu'));
  await t.open(find.text('Signature Cut').hitTestable());
  await t.open(find.text('Scalp massage'));
  await t.open(find.text('Choose a time'));
  await t.open(find.byType(ChoiceChip));
}

void main() => screenTour(
  name: 'salonly',
  seed: mockSeed,
  app: (services) => SalonlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('menu', (t) => t.open(find.text('Full menu'))),
    Shot('service', (t) async {
      await t.open(find.text('Full menu'));
      await t.open(find.text('Signature Cut').hitTestable());
    }),
    Shot('choose_time', _pickTime),
    Shot('review_booking', (t) async {
      await _pickTime(t);
      await t.open(find.textContaining('Continue'));
      await t.open(find.textContaining('ROSE-4821'));
    }),
    Shot('booked', (t) async {
      await _pickTime(t);
      await t.open(find.textContaining('Continue'));
      await t.open(find.textContaining('Confirm'));
    }),
    Shot('artists', (t) => t.tab(1)),
    Shot('artist', (t) async {
      await t.tab(1);
      await t.open(find.text('Rosa Villar').hitTestable());
    }),
    Shot('visits', (t) => t.tab(2)),
    Shot('visit', (t) async {
      await t.tab(2);
      await t.open(find.text('Glow Facial').hitTestable());
    }),
    Shot('write_review', (t) async {
      await t.open(find.byTooltip('Notices'));
      await t.open(find.textContaining('How was your'));
      await t.tapAt(
        t.getCenter(find.byType(RatingStars)) + const Offset(96, 0),
      );
    }),
    Shot('notices', (t) => t.open(find.byTooltip('Notices'))),
    Shot('rewards', (t) => t.tab(3)),
    Shot('gift_cards', (t) async {
      await t.tab(3);
      await t.open(find.text('Gift cards'));
    }),
    Shot('gift_form', (t) async {
      await t.tab(3);
      await t.open(find.text('Gift cards'));
      await t.open(find.text('Send a gift card'));
      await t.enterText(find.byType(EditableText).first, 'Nadia');
      await t.enterText(find.byType(EditableText).last, 'Happy birthday!');
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('desk_day', _desk),
    Shot('desk_new_visit', (t) async {
      await _desk(t);
      await t.open(find.text('Visit'));
      await t.open(find.byType(DropdownButtonFormField<String>));
      await t.open(find.text('Nadia Belmont').last);
      await t.drag(find.byType(ListView).last, const Offset(0, 200));
    }),
    Shot('desk_checkout', (t) async {
      await _desk(t);
      final arrived = find.textContaining('· In the chair');
      if (arrived.evaluate().isEmpty) {
        await t.open(find.textContaining('· Booked'));
        await t.open(find.text('Check in'));
      } else {
        await t.open(arrived);
      }
      await t.open(find.textContaining('Take payment'));
    }),
    Shot('desk_block_time', (t) async {
      await _desk(t);
      await t.open(find.byTooltip('Block time'));
    }),
    Shot('desk_guests', (t) async {
      await _desk(t);
      await t.tab(1);
    }),
    Shot('desk_guest', (t) async {
      await _desk(t);
      await t.tab(1);
      await t.open(find.text('Nadia Belmont').hitTestable());
    }),
    Shot('desk_menu', (t) async {
      await _desk(t);
      await t.tab(2);
    }),
    Shot('desk_service_form', (t) async {
      await _desk(t);
      await t.tab(2);
      await t.open(find.text('Balayage').hitTestable());
    }),
    Shot('desk_insights', (t) async {
      await _desk(t);
      await t.tab(3);
    }),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
