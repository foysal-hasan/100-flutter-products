import 'package:meetly/app.dart';
import 'package:meetly/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _past(WidgetTester t, String title) async {
  await t.open(find.text('Past'));
  await t.open(find.text(title));
}

Future<void> _live(WidgetTester t) async {
  await t.open(find.text('Product weekly'));
  await t.open(find.text('Start'));
}

void main() => screenTour(
  name: 'meetly',
  seed: mockSeed,
  app: (services) => MeetlyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('meetings', (t) async {}),
    Shot('past_meetings', (t) => t.open(find.text('Past'))),
    Shot('meeting', (t) => t.open(find.text('Board preparation'))),
    Shot('live_meeting', (t) async {
      await _live(t);
      await t.open(find.text('Done, next topic'));
      await t.enterText(
        find.byKey(const ValueKey('topic_notes')),
        'Most people stop at the team invite. Try making it optional.',
      );
      t.testTextInput.hide();
    }),
    Shot('capture_action', (t) async {
      await _live(t);
      await t.open(find.text('Action'));
      await t.enterText(
        find.byKey(const ValueKey('item_text')),
        'Make the team invite optional',
      );
      await settle(t);
      await t.open(find.text('Nadia'));
    }),
    Shot('closed_meeting', (t) => _past(t, 'Pricing workshop')),
    Shot('minutes', (t) async {
      await _past(t, 'Pricing workshop');
      await t.open(find.text('Minutes'));
    }),
    Shot('plan_next', (t) async {
      await _past(t, 'Pricing workshop');
      await t.open(find.text('Plan next'));
    }),
    Shot('new_meeting', (t) async {
      await t.open(find.text('Meeting'));
      await t.open(find.text('Decision meeting'));
      await t.open(find.text('Nadia'));
      await t.open(find.text('Tomas'));
    }),
    Shot('follow_ups', (t) => t.tab(1)),
    Shot('decisions', (t) => t.tab(2)),
    Shot('decision', (t) async {
      await t.tab(2);
      await t.open(find.text('Launch with two paid tiers'));
    }),
    Shot('people', (t) => t.tab(3)),
    Shot('person', (t) async {
      await t.tab(3);
      await t.open(find.text('Owen Achebe'));
    }),
    Shot('insights', (t) => t.tab(4)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox'))),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search'));
      await t.enterText(find.byType(TextField).first, 'pricing');
    }),
    Shot('templates', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Agenda templates'));
    }),
    Shot('edit_template', (t) async {
      await t.open(find.byTooltip('Settings'));
      await t.open(find.text('Agenda templates'));
      await t.open(find.text('Weekly team sync'));
    }),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('meetings_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
