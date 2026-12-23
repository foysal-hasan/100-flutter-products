import 'package:amora/app.dart';
import 'package:amora/data/mock_seed.dart';

import 'support/test_app.dart';

void main() => screenTour(
  name: 'amora',
  seed: mockSeed,
  app: (services) => AmoraApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('age_check', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
      await t.enterText(find.byType(TextFormField).at(0), 'Kim Vale');
      await t.enterText(find.byType(TextFormField).at(1), 'kim@mail.example');
      await t.enterText(find.byType(TextFormField).at(2), 'longenough');
      await t.open(find.text('Create account'));
    }, signedIn: false),
    Shot('discover', (t) async {}),
    Shot('profile', (t) => t.open(find.text('Read more'))),
    Shot('profile_prompts', (t) async {
      await t.open(find.text('Read more'));
      await t.drag(find.byType(ListView).last, const Offset(0, -560));
    }),
    Shot('like_with_note', (t) async {
      await t.open(find.text('Read more'));
      await t.open(find.byTooltip('Like this answer'));
      await t.enterText(
        find.byType(TextField).last,
        'Same. Every single time.',
      );
      FocusManager.instance.primaryFocus?.unfocus();
    }),
    Shot('filters', (t) => t.open(find.byTooltip('Filters'))),
    Shot('likes', (t) => t.tab(1)),
    Shot('match', (t) async {
      await t.tab(1);
      await t.open(find.text('Marcus, 34').hitTestable());
      await t.open(find.text('Like'));
    }),
    Shot('matches', (t) => t.tab(2)),
    Shot('chat', (t) async {
      await t.tab(2);
      await t.open(find.text('Greta'));
    }),
    Shot('chat_warning', (t) async {
      await t.tab(2);
      await t.open(find.text('Caspian'));
    }),
    Shot('plan_date', (t) async {
      await t.tab(2);
      await t.open(find.text('Maren'));
      await t.open(find.byTooltip('Plan a date'));
      await t.open(find.text('Late museum opening'));
    }),
    Shot('dates', (t) => t.tab(3)),
    Shot('date_details', (t) async {
      await t.tab(3);
      await t.open(find.text('Pottery drop-in, then noodles').hitTestable());
    }),
    Shot('you', (t) => t.tab(4)),
    Shot('portrait', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Change portrait'));
    }),
    Shot('edit_profile', (t) async {
      await t.tab(4);
      await t.open(find.text('Edit profile and prompts'));
    }),
    Shot('quiz', (t) async {
      await t.tab(4);
      await t.open(find.text('Match quiz'));
    }),
    Shot('safety_centre', (t) async {
      await t.tab(4);
      await t.open(find.text('Safety centre'));
    }),
    Shot('blocked_and_reports', (t) async {
      await t.tab(4);
      await t.open(find.text('Safety centre'));
      await t.open(find.text('Blocked people and reports'));
    }),
    Shot('report', (t) async {
      await t.tab(2);
      await t.open(find.text('Caspian'));
      await t.open(find.text('Report Caspian'));
      await t.open(find.text('Spam or scam'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('discover_dark', (t) async {}, mode: ThemeMode.dark),
    Shot('matches_dark', (t) => t.tab(2), mode: ThemeMode.dark),
  ],
);
