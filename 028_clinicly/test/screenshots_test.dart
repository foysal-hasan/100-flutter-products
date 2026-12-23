import 'package:clinicly/app.dart';
import 'package:clinicly/data/mock_seed.dart';

import 'support/test_app.dart';

/// First bookable time offered by the slot picker.
final _firstTime = find.descendant(
  of: find.byType(ChoiceChip),
  matching: find.textContaining(RegExp(r'^\d\d:\d\d$')),
);

void main() => screenTour(
  name: 'clinicly',
  seed: mockSeed,
  app: (services) => CliniclyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('find', (t) => t.tab(1)),
    Shot('filter', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter and sort'));
    }),
    Shot('doctor', (t) async {
      await t.tab(1);
      await t.open(find.text('Dr. Amara Lindqvist').hitTestable());
    }),
    Shot('reviews', (t) async {
      await t.tab(1);
      await t.open(find.text('Dr. Amara Lindqvist').hitTestable());
      await t.open(find.text('See all'));
    }),
    Shot('clinic', (t) async {
      await t.tab(1);
      await t.open(find.text('Dr. Amara Lindqvist').hitTestable());
      await t.open(find.text('Fernhill Practice'));
    }),
    Shot('booking', (t) async {
      await t.tab(1);
      await t.open(find.text('Dr. Amara Lindqvist').hitTestable());
      await t.open(find.textContaining('Book a visit'));
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
      await settle(t);
      await t.open(_firstTime);
    }),
    Shot('booked', (t) async {
      await t.tab(1);
      await t.open(find.text('Dr. Amara Lindqvist').hitTestable());
      await t.open(find.textContaining('Book a visit'));
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
      await settle(t);
      await t.open(_firstTime);
      await t.open(find.textContaining(RegExp('^Book ')).last);
    }),
    Shot('visits', (t) => t.tab(2)),
    Shot('visit_upcoming', (t) async {
      await t.tab(2);
      await t.open(find.text('Dr. Selin Arcadia').hitTestable());
    }),
    Shot('check_in', (t) => t.open(find.text('Check in online'))),
    Shot('visit_past', (t) async {
      await t.tab(2);
      await t.open(find.text('Past'));
      await t.open(find.text('Dr. Priya Valcourt').hitTestable());
    }),
    Shot('review', (t) async {
      await t.tab(2);
      await t.open(find.text('Past'));
      await t.open(find.text('Dr. Priya Valcourt').hitTestable());
      await t.open(find.text('Review this visit'));
      await t.open(find.byIcon(Icons.star_outline_rounded).last);
    }),
    Shot('records', (t) => t.tab(3)),
    Shot('lab_result', (t) async {
      await t.tab(3);
      await t.open(find.text('Cholesterol and kidney panel'));
    }),
    Shot('messages', (t) => t.tab(4)),
    Shot('chat', (t) async {
      await t.tab(4);
      await t.open(find.text('Dr. Priya Valcourt').hitTestable());
    }),
    Shot('bills', (t) => t.open(find.text('to pay'))),
    Shot('pay_bill', (t) async {
      await t.open(find.text('to pay'));
      await t.open(find.text('Consultation, Dr. Valcourt'));
    }),
    Shot('family', (t) => t.open(find.text('Family and insurance'))),
    Shot('patient_details', (t) async {
      await t.open(find.text('Family and insurance'));
      await t.open(find.byIcon(Icons.edit_outlined).at(1));
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
