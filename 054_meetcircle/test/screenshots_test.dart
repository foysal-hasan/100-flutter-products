import 'package:meetcircle/app.dart';
import 'package:meetcircle/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'meetcircle',
  seed: mockSeed,
  app: (services) => MeetcircleApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('discover', (t) async {}),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('map', (t) => t.open(find.byTooltip('Map'))),
    Shot('event', (t) => t.open(find.text('Street Food Crawl'))),
    Shot('event_talk', (t) async {
      await t.open(find.text('Vinyl & Vermouth'));
      await t.scrollUntilVisible(
        find.text('Questions and updates'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await t.drag(find.byType(ListView).last, const Offset(0, -260));
    }),
    Shot('rsvp', (t) async {
      await t.open(find.text('Street Food Crawl'));
      await t.open(find.text('Join'));
      await t.open(find.byTooltip('Increase'));
    }),
    Shot('host_event', (t) => t.open(find.text('Host'))),
    Shot('guest_list', (t) async {
      await t.tab(4);
      await t.open(find.text('Half-Finished Build Night').hitTestable());
      await t.open(find.text('Guest list'));
    }),
    Shot('plans', (t) => t.tab(1)),
    Shot('circles', (t) => t.tab(2)),
    Shot('circle', (t) async {
      await t.tab(2);
      await t.open(find.text('Half-Finished Club'));
    }),
    Shot('edit_circle', (t) async {
      await t.tab(2);
      await t.open(find.text('Half-Finished Club'));
      await t.open(find.byTooltip('Edit circle'));
    }),
    Shot('ask_to_join', (t) async {
      await t.tab(2);
      await t.open(find.text('Wall People').hitTestable());
      await t.open(find.text('Ask to join'));
    }),
    Shot('inbox', (t) => t.tab(3)),
    Shot('you', (t) => t.tab(4)),
    Shot('edit_profile', (t) async {
      await t.tab(4);
      await t.open(find.byIcon(Icons.edit_outlined));
    }),
    Shot('past_event', (t) async {
      await t.tab(1);
      await t.open(find.text('Past'));
      await t.open(find.text('Winter Soup Swap').hitTestable());
      await t.scrollUntilVisible(
        find.text('Questions and updates'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
    }),
    Shot('member', (t) async {
      await t.open(find.text('Vinyl & Vermouth'));
      await t.open(find.text('Hosted by Joel Varga'));
    }),
    Shot('report', (t) async {
      await t.open(find.text('Street Food Crawl'));
      await t.open(find.byTooltip('Event options'));
      await t.open(find.text('Report event'));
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
    Shot('discover_dark', (t) async {}, mode: ThemeMode.dark),
    Shot(
      'map_dark',
      (t) => t.open(find.byTooltip('Map')),
      mode: ThemeMode.dark,
    ),
  ],
);
