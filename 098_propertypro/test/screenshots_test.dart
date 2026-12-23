import 'package:propertypro/app.dart';
import 'package:propertypro/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _agency(WidgetTester t) async {
  await t.open(find.byTooltip('Settings'));
  await t.open(find.text('Agency desk'));
}

Future<void> _open(WidgetTester t, String home) async {
  await t.enterText(find.byType(EditableText).first, home);
  await settle(t);
  await t.open(find.textContaining(home).hitTestable().last);
}

Future<void> _scroll(WidgetTester t, double by) async {
  await t.drag(find.byType(Scrollable).hitTestable().first, Offset(0, -by));
  await settle(t);
}

void main() => screenTour(
  name: 'propertypro',
  seed: mockSeed,
  app: (services) => PropertyProApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('homes', (t) async {}),
    Shot('map', (t) async {
      await t.open(find.text('Map'));
      await t.tap(find.text(r'$569K'));
      await settle(t);
    }),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('home_detail', (t) => _open(t, 'Juniper')),
    Shot('home_plan_and_price', (t) async {
      await _open(t, 'Juniper');
      await t.dragFrom(const Offset(180, 400), const Offset(0, -340));
      await settle(t);
      await t.dragFrom(const Offset(180, 400), const Offset(0, -340));
      await settle(t);
      await t.dragFrom(const Offset(180, 400), const Offset(0, -240));
    }),
    Shot('agent', (t) async {
      await _open(t, 'Juniper');
      await t.open(find.textContaining('days on the market'));
    }),
    Shot('book_viewing', (t) async {
      await _open(t, 'Granary');
      await t.open(find.text('Book viewing'));
      await t.open(find.text('16:00'));
    }),
    Shot('make_offer', (t) async {
      await _open(t, 'Granary');
      await t.open(find.text('Make an offer'));
      await t.enterText(find.byType(EditableText).first, '715000');
    }),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('saved', (t) => t.tab(1)),
    Shot('compare', (t) async {
      await t.tab(1);
      for (var i = 0; i < 3; i++) {
        await t.tap(find.byType(Checkbox).at(i));
        await settle(t);
      }
      await t.open(find.textContaining('side by side'));
    }),
    Shot('viewings', (t) => t.tab(2)),
    Shot('viewing_feedback', (t) async {
      await t.tab(2);
      await t.open(find.text('Done'));
    }),
    Shot('offer', (t) async {
      await t.tab(2);
      await t.open(find.text('Offers'));
      await t.open(find.text(r'$698,000'));
    }),
    Shot('budget', (t) => t.tab(3)),
    Shot('repayment_plan', (t) async {
      await t.tab(3);
      await t.open(find.text('Repayment plan'));
      await t.drag(
        find.byType(Slider).hitTestable().first,
        const Offset(50, 0),
      );
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('agency_desk', _agency),
    Shot('agency_listings', (t) async {
      await _agency(t);
      await t.tab(1);
    }),
    Shot('agency_edit_listing', (t) async {
      await _agency(t);
      await t.tab(1);
      await t.open(find.text('18 Juniper Crescent').hitTestable());
      await t.open(find.byTooltip('Edit listing'));
    }),
    Shot('agency_offers', (t) async {
      await _agency(t);
      await t.tab(2);
    }),
    Shot('agency_offer', (t) async {
      await _agency(t);
      await t.tab(2);
      await t.open(find.textContaining('Jonah Pike').hitTestable());
    }),
    Shot('homes_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('budget_dark', (t) async {
      await t.tab(3);
      await _scroll(t, 700);
    }, mode: ThemeMode.dark),
  ],
);
