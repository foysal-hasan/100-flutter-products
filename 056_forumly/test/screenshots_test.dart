import 'package:forumly/app.dart';
import 'package:forumly/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'forumly',
  seed: mockSeed,
  app: (services) => ForumlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('feed', (t) async {}),
    Shot('thread', (t) => t.open(find.textContaining('made spacing click'))),
    Shot('answered_question', (t) async {
      await t.open(find.text('Yellow leaves on basil after repotting'));
    }),
    Shot('new_thread', (t) async {
      await t.open(find.text('New thread'));
      await t.open(find.text('Choose a community'));
      await t.open(find.text('Balcony Growers'));
      await t.enterText(
        find.byType(TextFormField).first,
        'Why do basil leaves turn yellow?',
      );
    }),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.enterText(find.byType(TextField).first, 'design');
    }),
    Shot('search_filters', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.open(find.byTooltip('Filters'));
    }),
    Shot('communities', (t) => t.tab(1)),
    Shot('community', (t) async {
      await t.tab(1);
      await t.open(find.text('Balcony Growers'));
    }),
    Shot('start_community', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Start a community'));
    }),
    Shot('inbox', (t) => t.tab(2)),
    Shot('saved', (t) => t.tab(3)),
    Shot('profile', (t) => t.tab(4)),
    Shot('karma', (t) async {
      await t.tab(4);
      await t.open(find.text('karma'));
    }),
    Shot('moderation', (t) async {
      await t.tab(4);
      await t.open(find.text('Moderation'));
    }),
    Shot('drafts', (t) async {
      await t.tab(4);
      await t.open(find.text('Drafts'));
    }),
    Shot('member', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.enterText(find.byType(TextField).first, 'mina');
      await settle(t);
      await t.open(find.text('@minaok'));
    }),
    Shot('report', (t) async {
      await t.open(find.textContaining('made spacing click'));
      await t.open(find.byTooltip('Thread options'));
      await t.open(find.text('Report thread'));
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
    Shot('feed_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
