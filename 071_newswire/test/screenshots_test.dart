import 'package:newswire/app.dart';
import 'package:newswire/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'newswire',
  seed: mockSeed,
  app: (services) => NewswireApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot(
      'briefing',
      (t) => t.open(find.textContaining(RegExp(r'^Your \w+ briefing$'))),
    ),
    Shot(
      'live_coverage',
      (t) => t.open(find.text('Kestrel Delta flood watch')),
    ),
    Shot('article', (t) => t.open(find.textContaining('Harbour city').first)),
    Shot('article_highlights', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('The village that built'));
      await t.drag(
        find.byType(SingleChildScrollView).last,
        const Offset(0, -760),
      );
    }),
    Shot('highlight_sheet', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('The village that built'));
      await t.open(find.textContaining('Volunteers dug the trenches'));
    }),
    Shot('discussion', (t) async {
      await t.open(find.textContaining('Harbour city').first);
      await t.open(find.textContaining('Discussion ('));
    }),
    Shot('for_you', (t) => t.tab(1)),
    Shot('interests', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Manage interests'));
    }),
    Shot('topic', (t) async {
      await t.tab(2);
      await t.open(find.textContaining(RegExp(r'^Climate +\d')));
    }),
    Shot('reporter', (t) async {
      await t.tab(1);
      await t.open(find.widgetWithText(ActionChip, 'Mara Ellison'));
    }),
    Shot('search', (t) => t.tab(2)),
    Shot('search_results', (t) async {
      await t.tab(2);
      await t.enterText(find.byType(TextField).hitTestable(), 'cities');
    }),
    Shot('search_filters', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('library', (t) => t.tab(3)),
    Shot('reading_list', (t) async {
      await t.tab(3);
      await t.open(find.text('Weekend reads'));
    }),
    Shot('highlights', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Highlights'));
    }),
    Shot('you', (t) => t.tab(4)),
    Shot('history', (t) async {
      await t.tab(4);
      await t.open(find.text('Reading history'));
    }),
    Shot('my_comments', (t) async {
      await t.tab(4);
      await t.open(find.text('My comments'));
    }),
    Shot('alerts', (t) => t.open(find.byTooltip('Alerts'))),
    Shot('keyword_alerts', (t) async {
      await t.open(find.byTooltip('Alerts'));
      await t.open(find.byTooltip('Keyword alerts'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
