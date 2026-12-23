import 'package:pollster/app.dart';
import 'package:pollster/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openPoll(WidgetTester t, String question) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).first, question);
  await settle(t);
  await t.open(find.text(question).last);
}

void main() => screenTour(
  name: 'pollster',
  seed: mockSeed,
  app: (services) => PollsterApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('spotlight', (t) async {}),
    Shot('voted', (t) async {
      await t.open(find.text('Always').first);
    }),
    Shot('browse', (t) => t.tab(1)),
    Shot('browse_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('poll_results', (t) => _openPoll(t, 'Best seat in the cinema?')),
    Shot('ranked_ballot', (t) async {
      await _openPoll(t, 'Rank these Sunday activities');
      await t.open(find.text('Doing nothing at all'));
      await t.open(find.text('Long walk'));
    }),
    Shot('runoff', (t) async {
      await _openPoll(t, 'Rank the pastries');
      await t.open(find.text('How the winner is found'));
    }),
    Shot('comments', (t) async {
      await _openPoll(t, 'Subtitles on or off?');
      await t.open(find.text('Comments (1)'));
    }),
    Shot('new_poll', (t) async {
      await t.tab(2);
      await t.open(find.text('New poll'));
    }),
    Shot('my_polls', (t) => t.tab(2)),
    Shot('own_poll', (t) async {
      await t.tab(2);
      await t.open(find.text('Should our team move stand-up to 10:30?'));
    }),
    Shot('activity', (t) => t.tab(3)),
    Shot('insights', (t) => t.tab(4)),
    Shot('member', (t) async {
      await _openPoll(t, 'Best seat in the cinema?');
      await t.open(find.textContaining('Dara Finch ·'));
    }),
    Shot('report', (t) async {
      await _openPoll(t, 'Window or aisle?');
      await t.open(find.byTooltip('Poll options'));
      await t.open(find.text('Report poll'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('muted_and_blocked', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Muted and blocked'));
    }),
    Shot('spotlight_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
