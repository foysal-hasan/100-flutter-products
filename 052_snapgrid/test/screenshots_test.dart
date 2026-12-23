import 'package:snapgrid/app.dart';
import 'package:snapgrid/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'snapgrid',
  seed: mockSeed,
  app: (services) => SnapgridApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('feed', (t) async {}),
    Shot('story', (t) => t.open(find.bySemanticsLabel('Kenji story'))),
    Shot('post', (t) async {
      await t.open(find.byTooltip('Comments'));
      await t.drag(find.byType(ListView).last, const Offset(0, -330));
    }),
    Shot('post_menu', (t) => t.open(find.byTooltip('Post options'))),
    Shot('likers', (t) async {
      await t.tab(3);
      await t.open(find.bySemanticsLabel(RegExp('Sable Dunes')).hitTestable());
      await t.open(find.textContaining('Liked by').hitTestable());
    }),
    Shot('explore', (t) => t.tab(1)),
    Shot('tag', (t) async {
      await t.tab(1);
      await t.open(find.text('#desertlight'));
    }),
    Shot('creator', (t) async {
      await t.tab(1);
      await t.enterText(find.byType(TextField), 'mina');
      await settle(t);
      FocusManager.instance.primaryFocus?.unfocus();
      await t.open(find.text('Mina Castell').hitTestable());
    }),
    Shot('studio_library', (t) async {
      await t.open(find.byTooltip('Create post'));
      await t.open(find.bySemanticsLabel('Peaks, dusk'));
      await t.open(find.bySemanticsLabel('City, night'));
      await t.open(find.bySemanticsLabel('Lake, dawn'));
    }),
    Shot('studio_looks', (t) async {
      await t.open(find.byTooltip('Create post'));
      await t.open(find.bySemanticsLabel('Ocean, dusk'));
      await t.open(find.text('Looks'));
      await t.open(find.text('Clay'));
    }),
    Shot('studio_adjust', (t) async {
      await t.open(find.byTooltip('Create post'));
      await t.open(find.bySemanticsLabel('Lake, dawn'));
      await t.open(find.text('Adjust'));
    }),
    Shot('post_details', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Drafts and archive'));
      await t.open(find.textContaining('Two hours of fog'));
      await t.open(find.text('Next'));
    }),
    Shot('activity', (t) => t.tab(2)),
    Shot('profile', (t) => t.tab(3)),
    Shot('edit_profile', (t) async {
      await t.tab(3);
      await t.open(find.text('Edit profile'));
    }),
    Shot('insights', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Insights'));
    }),
    Shot('albums', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Albums'));
    }),
    Shot('album', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Albums'));
      await t.open(find.text('Print ideas'));
    }),
    Shot('drafts_archive', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Drafts and archive'));
    }),
    Shot('close_friends', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Close friends').last);
    }),
    Shot('report', (t) async {
      await t.open(find.byTooltip('Post options'));
      await t.open(find.text('Report'));
    }),
    Shot('safety', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Blocked, muted and reports'));
    }),
    Shot('settings', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('feed_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('profile_dark', (t) => t.tab(3), mode: ThemeMode.dark),
  ],
);
