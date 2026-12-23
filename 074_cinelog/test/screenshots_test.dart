import 'package:cinelog/app.dart';
import 'package:cinelog/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'cinelog',
  seed: mockSeed,
  app: (services) => CinelogApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_rating',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('diary', (t) async {}),
    Shot('diary_calendar', (t) => t.open(find.byTooltip('Show calendar'))),
    Shot('activity', (t) => t.open(find.byTooltip('Activity'))),
    Shot('film', (t) => t.open(find.text('The Salt Line'))),
    Shot('film_entries', (t) async {
      await t.open(find.text('The Kite Engineer'));
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
    }),
    Shot('log_film', (t) async {
      await t.open(find.text('The Salt Line'));
      await t.drag(find.byType(ListView).last, const Offset(0, -240));
      await settle(t);
      await t.tap(find.byTooltip('Edit entry').first);
    }),
    Shot('person', (t) async {
      await t.open(find.text('The Kite Engineer'));
      await t.open(find.text('Haru Minase'));
    }),
    Shot('films', (t) => t.tab(1)),
    Shot('film_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('coming_soon', (t) async {
      await t.tab(1);
      await t.open(find.text('Calendar'));
    }),
    Shot('watchlist', (t) => t.tab(2)),
    Shot('tonight', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('What are we watching'));
    }),
    Shot('friends', (t) => t.tab(3)),
    Shot('member', (t) async {
      await t.tab(3);
      await t.open(find.text('Mina'));
    }),
    Shot('profile', (t) => t.tab(4)),
    Shot('lists', (t) async {
      await t.tab(4);
      await t.open(find.text('All lists'));
    }),
    Shot('list', (t) async {
      await t.tab(4);
      await t.open(find.text('Films that made me call home'));
    }),
    Shot('list_add_films', (t) async {
      await t.tab(4);
      await t.open(find.text('Films that made me call home'));
      await t.open(find.byTooltip('Add films'));
      await t.open(find.text('Cartographers'));
      await t.open(find.text('Moss'));
    }),
    Shot('stats', (t) async {
      await t.tab(4);
      await t.open(find.text('Year in film'));
    }),
    Shot('badges', (t) async {
      await t.tab(4);
      await t.open(find.text('Badges'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('diary_light', (t) async {}, mode: ThemeMode.light),
  ],
);
