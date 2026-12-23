import 'package:daybook/app.dart';
import 'package:daybook/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _settings(WidgetTester t) => t.open(find.byTooltip('Settings'));

void main() => screenTour(
  name: 'daybook',
  seed: mockSeed,
  app: (services) => DaybookApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_moods', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('journal', (t) async {}),
    Shot('entry', (t) => t.open(find.text('Soup and stories'))),
    Shot('write_entry', (t) async {
      await t.open(find.byTooltip('Write an entry'));
      await t.enterText(
        find.byKey(const ValueKey('title')),
        'Frost on the tomatoes',
      );
      await t.enterText(
        find.byKey(const ValueKey('body')),
        'Moved the pots inside at midnight in my coat and slippers. '
        'The neighbour waved from her window as if this were normal.',
      );
      await t.drag(find.byType(ListView).first, const Offset(0, -260));
      await settle(t);
      await t.tap(find.text('Good'));
    }),
    Shot('calendar', (t) => t.tab(1)),
    Shot('year_in_moods', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Year view'));
    }),
    Shot('look_back', (t) => t.tab(2)),
    Shot('letters', (t) async {
      await t.tab(2);
      await t.open(find.text('Letters'));
    }),
    Shot('letter', (t) async {
      await t.tab(2);
      await t.open(find.text('Letters'));
      await t.open(find.textContaining('after the first winter'));
    }),
    Shot('write_letter', (t) async {
      await t.tab(2);
      await t.open(find.text('Letters'));
      await t.open(find.text('Write a letter'));
    }),
    Shot('insights', (t) => t.tab(3)),
    Shot('mood_patterns', (t) async {
      await t.tab(3);
      await t.drag(find.byType(ListView).last, const Offset(0, -420));
    }),
    Shot('milestones', (t) async {
      await t.tab(3);
      await t.open(find.textContaining('milestones'));
    }),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.enterText(find.byType(TextField).first, 'canal');
    }),
    Shot('prompts', (t) => t.open(find.text('All prompts'))),
    Shot('prompt', (t) async {
      await t.open(find.text('All prompts'));
      await t.open(find.text('What made you smile today?').hitTestable());
    }),
    Shot('journals', (t) => t.open(find.byTooltip('Journals'))),
    Shot('reader', (t) async {
      await t.open(find.byTooltip('Journals'));
      await t.open(find.text('Travel'));
      for (var i = 0; i < 6; i++) {
        await t.fling(find.byType(PageView), const Offset(-300, 0), 1200);
        await settle(t);
      }
    }),
    Shot('book_cover', (t) async {
      await t.open(find.byTooltip('Journals'));
      await t.open(find.text('Choir and music'));
    }),
    Shot('export', (t) async {
      await _settings(t);
      await t.open(find.text('Export as Markdown'));
    }),
    Shot('passcode', (t) async {
      await _settings(t);
      await t.open(find.text('Passcode lock'));
    }),
    Shot('locked', (t) async {
      await _settings(t);
      await t.open(find.text('Passcode lock'));
      for (final digit in '27182718'.split('')) {
        await t.open(find.byKey(ValueKey('pad_$digit')));
      }
      await t.open(find.text('Lock now'));
      await t.open(find.byKey(const ValueKey('pad_2')));
      await t.open(find.byKey(const ValueKey('pad_7')));
    }),
    Shot('settings', _settings),
    Shot('journal_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
