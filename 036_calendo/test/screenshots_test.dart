import 'package:calendo/app.dart';
import 'package:calendo/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _openEvent(WidgetTester t, String query, String title) async {
  await t.open(find.byTooltip('Search events'));
  await t.enterText(find.byType(TextField), query);
  await settle(t);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'calendo',
  seed: mockSeed,
  app: (services) => CalendoApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('onboarding_quick_add', (t) async {
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('month', (t) async {}),
    Shot('schedule_day', (t) => t.tab(1)),
    Shot('schedule_week', (t) async {
      await t.tab(1);
      await t.open(find.text('Week'));
    }),
    Shot('agenda', (t) => t.tab(2)),
    Shot('inbox', (t) => t.tab(3)),
    Shot('calendars', (t) => t.tab(4)),
    Shot('quick_add', (t) async {
      await t.open(find.byTooltip('New event').hitTestable());
      await t.enterText(
        find.byKey(const ValueKey('quick_text')),
        'Swim every saturday 8am at City Baths',
      );
    }),
    Shot('event_editor', (t) async {
      await t.open(find.byTooltip('New event').hitTestable());
      await t.open(find.textContaining('Full form'));
      await t.enterText(find.byKey(const ValueKey('title')), 'Budget sync');
    }),
    Shot('repeat', (t) async {
      await _openEvent(t, 'yoga', 'Yoga');
      await t.open(find.byTooltip('Edit event'));
      await t.open(find.text('Repeat'));
    }),
    Shot('event_detail', (t) => _openEvent(t, 'quarterly', 'Quarterly review')),
    Shot('edit_scope', (t) async {
      await _openEvent(t, 'yoga', 'Yoga');
      await t.open(find.byTooltip('Delete event'));
    }),
    Shot('search', (t) async {
      await t.open(find.byTooltip('Search events'));
      await t.enterText(find.byType(TextField), 'priya');
    }),
    Shot('find_a_time', (t) async {
      await t.tab(4);
      await t.open(find.text('Find a time'));
      await t.open(find.text('Priya'));
      await t.open(find.text('Dana'));
    }),
    Shot('insights', (t) async {
      await t.tab(4);
      await t.open(find.text('Time insights'));
    }),
    Shot('people', (t) async {
      await t.tab(4);
      await t.open(find.text('People'));
    }),
    Shot('person', (t) async {
      await t.tab(4);
      await t.open(find.text('People'));
      await t.open(find.text('Priya Raman'));
    }),
    Shot('templates', (t) async {
      await t.tab(4);
      await t.open(find.text('Templates'));
    }),
    Shot('calendar_detail', (t) async {
      await t.tab(4);
      await t.open(find.text('Health'));
    }),
    Shot('import', (t) async {
      await t.tab(4);
      await t.open(find.text('Social'));
      await t.open(find.text('Import'));
      await t.enterText(
        find.byKey(const ValueKey('ics_text')),
        'BEGIN:VCALENDAR\nBEGIN:VEVENT\nSUMMARY:Choir rehearsal\n'
        'DTSTART:20270114T190000\nDTEND:20270114T203000\n'
        'RRULE:FREQ=WEEKLY;COUNT=8\nEND:VEVENT\nEND:VCALENDAR',
      );
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('month_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
