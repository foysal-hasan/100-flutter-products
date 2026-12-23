import 'package:inkpad/app.dart';
import 'package:inkpad/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _trip(WidgetTester t) => t.open(find.text('Lisbon in spring'));

Future<void> _menu(WidgetTester t, String item) async {
  await _trip(t);
  await t.open(find.byTooltip('Note menu'));
  await t.open(find.text(item));
}

Future<void> _library(WidgetTester t, String entry) async {
  await t.tab(1);
  await t.open(find.text(entry));
}

void main() => screenTour(
  name: 'inkpad',
  seed: mockSeed,
  app: (services) => InkpadApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('notes', (t) async {}),
    Shot('selection', (t) async {
      await t.longPress(find.text('Lisbon in spring'));
      await settle(t);
      await t.open(find.text('Lemon pasta'));
    }),
    Shot('note', _trip),
    Shot('editor', (t) async {
      await t.open(find.text('Talk outline'));
      await t.open(find.byTooltip('Edit note'));
    }),
    Shot('link_a_note', (t) async {
      await _trip(t);
      await t.open(find.byTooltip('Edit note'));
      await t.open(find.byTooltip('Link a note'));
    }),
    Shot('reminder', (t) async {
      await _trip(t);
      await t.open(find.byTooltip('Reminder'));
    }),
    Shot('labels_sheet', (t) => _menu(t, 'Labels')),
    Shot('version_history', (t) => _menu(t, 'Version history')),
    Shot('version', (t) async {
      await _menu(t, 'Version history');
      await t.open(find.text('Lisbon?'));
    }),
    Shot('search', (t) async {
      await t.open(find.text('Search notes'));
      await t.enterText(find.byType(TextField), 'book');
    }),
    Shot('search_suggestions', (t) => t.open(find.text('Search notes'))),
    Shot('library', (t) => t.tab(1)),
    Shot('notebook', (t) => _library(t, 'Kitchen')),
    Shot('manage_labels', (t) => _library(t, 'Manage')),
    Shot('templates', (t) => _library(t, 'Templates')),
    Shot('edit_template', (t) async {
      await _library(t, 'Templates');
      await t.open(find.byTooltip('Edit Weekly review'));
    }),
    Shot('trash', (t) => _library(t, 'Trash')),
    Shot('reminders', (t) => t.tab(2)),
    Shot('journal', (t) => t.tab(3)),
    Shot('settings', (t) => t.open(find.byTooltip('Settings'))),
    Shot('notes_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
