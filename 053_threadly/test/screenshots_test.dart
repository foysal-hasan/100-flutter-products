import 'package:threadly/app.dart';
import 'package:threadly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openThread(WidgetTester t) async {
  await t.tab(4);
  await t.open(
    find.textContaining('Wrote the docs', findRichText: true).hitTestable(),
  );
}

void main() => screenTour(
  name: 'threadly',
  seed: mockSeed,
  app: (services) => ThreadlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('for_you', (t) async {}),
    Shot('following', (t) => t.open(find.text('Following'))),
    Shot('circle_feed', (t) => t.open(find.text('Makers'))),
    Shot('thread', _openThread),
    Shot('note_history', (t) async {
      await _openThread(t);
      await t.open(find.text('Edited').hitTestable());
    }),
    Shot('reactions', (t) async {
      await _openThread(t);
      await t.open(find.text('See who reacted'));
    }),
    Shot('reader', (t) async {
      await _openThread(t);
      await t.open(find.text('Read'));
    }),
    Shot('compose_thread', (t) async {
      await t.open(find.byTooltip('Compose'));
      await t.enterText(
        find.byType(TextField).last,
        'Three rules for error messages, learned the slow way.',
      );
      await t.open(find.byTooltip('Add another note'));
      await t.enterText(
        find.byType(TextField).last,
        'One: say what happened before saying sorry.',
      );
      await t.open(find.byTooltip('Add poll'));
    }),
    Shot('note_menu', (t) async {
      await _openThread(t);
      await t.open(find.byTooltip('Note options').hitTestable());
    }),
    Shot('search_discover', (t) => t.tab(1)),
    Shot('search_results', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField).first, '#craft');
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('writer', (t) async {
      await t.tab(1);
      await t.open(find.text('Vera Lindholm').hitTestable());
    }),
    Shot('activity', (t) => t.tab(2)),
    Shot('bookmarks', (t) => t.tab(3)),
    Shot('drafts', (t) async {
      await t.tab(3);
      await t.open(find.text('Drafts 2'));
    }),
    Shot('circles', (t) => t.open(find.byTooltip('Circles'))),
    Shot('circle', (t) async {
      await t.open(find.byTooltip('Circles'));
      await t.open(find.text('Book people'));
    }),
    Shot('new_circle', (t) async {
      await t.open(find.byTooltip('Circles'));
      await t.open(find.byTooltip('New circle'));
      await t.enterText(find.byType(TextFormField).at(0), 'Type nerds');
      await t.enterText(find.byType(TextFormField).at(1), 'Kerning, mostly.');
      FocusManager.instance.primaryFocus?.unfocus();
      await settle(t);
      await t.tap(find.byType(Checkbox).at(0));
      await t.tap(find.byType(Checkbox).at(1));
    }),
    Shot('profile', (t) => t.tab(4)),
    Shot('followers', (t) async {
      await t.tab(4);
      await t.open(find.textContaining('followers'));
    }),
    Shot('edit_profile', (t) async {
      await t.tab(4);
      await t.open(find.text('Edit profile'));
    }),
    Shot('writing_habit', (t) async {
      await t.tab(4);
      await t.open(find.text('Writing habit'));
    }),
    Shot('muted_words', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Muted words'));
    }),
    Shot('report', (t) async {
      await t.open(find.byTooltip('Note options'));
      await t.open(find.text('Report'));
    }),
    Shot('safety', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Blocked, muted and reports'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('for_you_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('thread_dark', _openThread, mode: ThemeMode.dark),
  ],
);
