import 'package:hydrate/app.dart';
import 'package:hydrate/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'hydrate',
  seed: mockSeed,
  app: (services) => HydrateApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_drinks',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('today', (t) async {}),
    Shot('add_drink', (t) => t.open(find.text('Other drink or amount'))),
    Shot('adjust_goal', (t) => t.open(find.text('Sweating more today?'))),
    Shot('reminders', (t) => t.open(find.byTooltip('Reminders'))),
    Shot('history', (t) => t.tab(1)),
    Shot('day', (t) async {
      await t.tab(1);
      await t.tap(find.byTooltip('Previous month'));
      await settle(t);
      await t.open(find.text('28'));
    }),
    Shot('insights', (t) => t.tab(2)),
    Shot('insights_patterns', (t) async {
      await t.tab(2);
      await t.open(find.text('30 days'));
      await t.drag(find.byType(ListView).last, const Offset(0, -700));
    }),
    Shot('goal', (t) async {
      await t.tab(2);
      await t.open(find.text('Daily goal'));
    }),
    Shot('caffeine', (t) async {
      await t.tab(2);
      await t.open(find.text('Caffeine'));
    }),
    Shot('awards', (t) async {
      await t.tab(2);
      await t.open(find.text('Awards'));
    }),
    Shot('drinks', (t) => t.tab(3)),
    Shot('drink_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('Coffee'));
    }),
    Shot('new_drink', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('New drink'));
    }),
    Shot('edit_cup', (t) async {
      await t.tab(3);
      await t.open(find.text('Bottle').last);
    }),
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
