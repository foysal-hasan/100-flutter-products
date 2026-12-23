import 'package:bookclub/app.dart';
import 'package:bookclub/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openClub(WidgetTester t, String name, [String? tab]) async {
  await t.tab(1);
  await t.open(find.text(name));
  if (tab != null) await t.open(find.text(tab));
}

void main() => screenTour(
  name: 'bookclub',
  seed: mockSeed,
  app: (services) => BookClubApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('shelf', (t) async {}),
    Shot('book', (t) => t.open(find.text('The Salt Orchard').last)),
    Shot('session', (t) => t.open(find.text('Read now'))),
    Shot('log_page', (t) async {
      await t.open(find.byTooltip('Set page'));
      await t.enterText(find.byType(TextFormField), '260');
    }),
    Shot('library', (t) => t.open(find.byTooltip('Find a book'))),
    Shot('add_book', (t) async {
      await t.open(find.byTooltip('Find a book'));
      await t.open(find.byTooltip('Add a book'));
      await t.enterText(find.byType(TextFormField).at(0), 'Harbour Lights');
      await t.enterText(find.byType(TextFormField).at(1), 'Ada Finch');
    }),
    Shot('journal', (t) => t.open(find.byTooltip('Journal'))),
    Shot('clubs', (t) => t.tab(1)),
    Shot('club', (t) => _openClub(t, 'The Slow Chapter')),
    Shot('club_talk', (t) => _openClub(t, 'The Slow Chapter', 'Talk')),
    Shot(
      'next_book_vote',
      (t) => _openClub(t, 'The Slow Chapter', 'Next book'),
    ),
    Shot('start_club', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Start a club'));
    }),
    Shot('meetings', (t) => t.tab(2)),
    Shot('meeting', (t) async {
      await t.tab(2);
      await t.open(find.text('Chapters 14 to 20'));
    }),
    Shot('schedule_meeting', (t) async {
      await t.tab(2);
      await t.open(find.text('Schedule'));
    }),
    Shot('activity', (t) => t.tab(3)),
    Shot('your_year', (t) => t.tab(4)),
    Shot('reader', (t) async {
      await _openClub(t, 'The Slow Chapter', 'People');
      await t.open(find.text('Rosa Tan'));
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
    Shot('shelf_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
