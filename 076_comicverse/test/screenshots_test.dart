import 'package:comicverse/app.dart';
import 'package:comicverse/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'comicverse',
  seed: mockSeed,
  app: (services) => ComicverseApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('browse', (t) => t.tab(1)),
    Shot('browse_filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Sort and filter'));
    }),
    Shot('series_detail', (t) async {
      await t.tab(1);
      await t.open(find.text('Hex Avenue'));
    }),
    Shot('creator', (t) async {
      await t.tab(1);
      await t.open(find.text('Hex Avenue'));
      await t.open(find.textContaining('Mina Solberg'));
    }),
    Shot('issue_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('Volt Runner #1'));
      await t.pageBack();
      await settle(t);
      await t.tab(1);
      await t.open(find.text('Captain Halcyon'));
      await t.open(find.text('Issue #10'));
    }),
    Shot('reader', (t) => t.open(find.text('Continue reading'))),
    Shot('reader_finish', (t) async {
      await t.open(find.text('Continue reading'));
      await t.open(find.text('End'));
    }),
    Shot('longbox', (t) => t.tab(2)),
    Shot('copy_form', (t) async {
      await t.tab(2);
      await t.open(find.text('Volt Runner #1'));
    }),
    Shot('storage_box', (t) async {
      await t.tab(2);
      await t.open(find.text('Horror and classics'));
    }),
    Shot('missing_issues', (t) async {
      await t.tab(2);
      await t.open(find.textContaining('missing issues'));
    }),
    Shot('pull_list', (t) => t.tab(3)),
    Shot('manage_pulls', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Manage series'));
    }),
    Shot('reading_lists', (t) => t.tab(4)),
    Shot('reading_list_detail', (t) async {
      await t.tab(4);
      await t.open(find.text('Gridfall crossover'));
    }),
    Shot('add_issues', (t) async {
      await t.tab(4);
      await t.open(find.text('Gridfall crossover'));
      await t.open(find.byTooltip('Add issues'));
      await t.open(find.text('Captain Halcyon'));
    }),
    Shot('insights', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Insights'));
    }),
    Shot('reading_log', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Insights'));
      await t.open(find.text('Reading log'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
