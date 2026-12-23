import 'package:wordsmith/app.dart';
import 'package:wordsmith/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'wordsmith',
  seed: mockSeed,
  app: (services) => WordsmithApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('today', (t) async {}),
    Shot('archive', (t) => t.open(find.text('Archive'))),
    Shot('dictionary', (t) => t.tab(1)),
    Shot('filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filter'));
    }),
    Shot('entry', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField), 'loquacious');
      await settle(t);
      await t.open(find.text('Loquacious'));
    }),
    Shot('new_entry', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Add your own word'));
    }),
    Shot('roots', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Word roots'));
    }),
    Shot('root', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Word roots'));
      await t.open(find.text('loqu, locut'));
    }),
    Shot('practice', (t) => t.tab(2)),
    Shot('flashcard', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('cards to review'));
      await t.open(find.text('Show meaning'));
    }),
    Shot('quiz_setup', (t) async {
      await t.tab(2);
      await t.open(find.text('Fill the gap'));
    }),
    Shot('quiz_answer', (t) async {
      await t.tab(2);
      await t.open(find.text('Fill the gap'));
      await t.open(find.textContaining('Start with'));
      await t.open(find.byType(AppCard));
    }),
    Shot('quiz_history', (t) async {
      await t.tab(2);
      await t.open(find.text('See all'));
    }),
    Shot('lists', (t) => t.tab(3)),
    Shot('list', (t) async {
      await t.tab(3);
      await t.open(find.text('Describing people'));
    }),
    Shot('notebook', (t) async {
      await t.tab(3);
      await t.open(find.text('Notebook'));
    }),
    Shot('progress', (t) => t.tab(4)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('today_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
