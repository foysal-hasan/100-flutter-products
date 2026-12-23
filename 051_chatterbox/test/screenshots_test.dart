import 'package:chatterbox/app.dart';
import 'package:chatterbox/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _act(WidgetTester t, String message) async {
  await t.longPress(find.text(message).first);
  await settle(t);
}

void main() => screenTour(
  name: 'chatterbox',
  seed: mockSeed,
  app: (services) => ChatterboxApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('chats', (t) async {}),
    Shot('direct_chat', (t) => t.open(find.text('Maya Lindqvist'))),
    Shot('group_chat', (t) => t.open(find.text('Weekend Hikers'))),
    Shot('message_actions', (t) async {
      await t.open(find.text('Maya Lindqvist'));
      await _act(t, 'Yes! The light in there is incredible');
    }),
    Shot('message_info', (t) async {
      await t.open(find.text('Theo Marsh'));
      await _act(t, 'Your bike is fixed');
      await t.open(find.text('Info'));
    }),
    Shot('forward', (t) async {
      await t.open(find.text('Maya Lindqvist'));
      await _act(t, 'Yes! The light in there is incredible');
      await t.open(find.text('Forward'));
      await t.tap(find.text('Weekend Hikers'));
      await t.tap(find.text('Priya Nair'));
    }),
    Shot('new_poll', (t) async {
      await t.open(find.text('Weekend Hikers'));
      await t.open(find.byTooltip('Attach or schedule'));
      await t.open(find.text('Poll'));
      await t.enterText(find.byType(TextField).at(0), 'Which way up?');
      await t.enterText(find.byType(TextField).at(1), 'Ridge path');
      await t.enterText(find.byType(TextField).at(2), 'Forest loop');
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('schedule_message', (t) async {
      await t.open(find.text('Maya Lindqvist'));
      await t.enterText(
        find.byType(TextField).last,
        'Storyboard is packed. See you at ten!',
      );
      await t.open(find.byTooltip('Attach or schedule'));
      await t.open(find.text('Schedule'));
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('photo_library', (t) async {
      await t.open(find.text('Maya Lindqvist'));
      await t.open(find.byTooltip('Attach or schedule'));
      await t.open(find.text('Photo'));
    }),
    Shot('photo', (t) async {
      await t.open(find.text('Weekend Hikers'));
      await t.open(find.text('Last time at the ridge'));
    }),
    Shot('group_info', (t) async {
      await t.open(find.text('Weekend Hikers'));
      await t.open(find.byTooltip('Chat info'));
    }),
    Shot('shared_media', (t) async {
      await t.open(find.text('Maya Lindqvist'));
      await t.open(find.byTooltip('Chat info'));
      await t.open(find.text('Photos and places'));
    }),
    Shot('new_group', (t) async {
      await t.open(find.byTooltip('New chat'));
      for (final name in ['Omar Haddad', 'Amara Cole', 'Caleb Osei']) {
        await t.open(find.text(name).hitTestable());
      }
      await t.open(find.text('Continue with 3 people'));
      await t.enterText(find.byType(TextField).first, 'Supper Club');
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search messages'));
      await t.enterText(find.byType(TextField).first, 'th');
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('requests', (t) => t.open(find.text('Message requests'))),
    Shot('request_decision', (t) async {
      await t.open(find.text('Message requests'));
      await t.open(find.text('Tomas Rivera'));
    }),
    Shot('people', (t) => t.tab(1)),
    Shot('contact', (t) async {
      await t.tab(1);
      await t.open(find.text('Maya Lindqvist').hitTestable());
    }),
    Shot('new_contact', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('New contact'));
      await t.enterText(find.byType(TextFormField).at(0), 'Juno Park');
      await t.enterText(find.byType(TextFormField).at(1), 'junopark');
      await t.enterText(
        find.byType(TextFormField).at(3),
        'Met at the ceramics fair.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('activity', (t) => t.tab(2)),
    Shot('you', (t) => t.tab(3)),
    Shot('starred', (t) async {
      await t.tab(3);
      await t.open(find.text('Starred messages'));
    }),
    Shot('scheduled', (t) async {
      await t.tab(3);
      await t.open(find.text('Scheduled').hitTestable());
    }),
    Shot('report', (t) async {
      await t.open(find.text('Priya Nair'));
      await _act(t, 'Reading now');
      await t.open(find.text('Report'));
      await t.open(find.text('Harassment or bullying'));
    }),
    Shot('safety', (t) async {
      await t.tab(3);
      await t.open(find.text('Blocked, muted and reports').hitTestable());
    }),
    Shot('settings', (t) async {
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot(
      'chat_dark',
      (t) => t.open(find.text('Weekend Hikers')),
      mode: ThemeMode.dark,
    ),
    Shot('chats_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
