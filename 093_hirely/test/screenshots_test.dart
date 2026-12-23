import 'package:hirely/app.dart';
import 'package:hirely/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _job(WidgetTester t, String title) async {
  await t.tab(1);
  await t.enterText(find.byType(TextField).first, title);
  await settle(t);
  await t.open(find.widgetWithText(InkWell, title));
}

Future<void> _application(WidgetTester t, String title) async {
  await t.tab(2);
  await t.open(find.text(title));
}

void main() => screenTour(
  name: 'hirely',
  seed: mockSeed,
  app: (services) => HirelyApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('home', (t) async {}),
    Shot('updates', (t) => t.open(find.byTooltip('Updates'))),
    Shot('jobs', (t) => t.tab(1)),
    Shot('filters', (t) async {
      await t.tab(1);
      await t.open(find.byTooltip('Filters'));
      await t.open(find.text('Engineering').last);
    }),
    Shot('job', (t) => _job(t, 'Flutter Developer')),
    Shot('company', (t) async {
      await _job(t, 'Flutter Developer');
      await t.open(find.text('Verde Market').first);
    }),
    Shot('review_form', (t) async {
      await _job(t, 'Flutter Developer');
      await t.open(find.text('Verde Market').first);
      await t.open(find.text('Write one'));
      await t.tapAt(
        t.getCenter(find.byType(RatingStars).last) + const Offset(44, 0),
      );
      final fields = find.byType(TextFormField);
      await t.enterText(fields.at(0), 'Mobile Engineer, contract');
      await t.enterText(
        fields.at(1),
        'Small team, clear goals and free bread.',
      );
      await t.enterText(fields.at(2), 'Release days could be calmer.');
    }),
    Shot('apply_documents', (t) async {
      await _job(t, 'Flutter Developer');
      await t.open(find.text('Apply now'));
      await t.open(find.textContaining('Short and direct'));
    }),
    Shot('apply_sent', (t) async {
      await _job(t, 'Flutter Developer');
      await t.open(find.text('Apply now'));
      await t.open(find.text('Continue'));
      final fields = find.byType(TextFormField);
      await t.enterText(fields.at(0), 'In eight weeks');
      await t.enterText(fields.at(1), 'The courier app at Swiftbox');
      await t.open(find.text('Continue'));
      await t.open(find.text('Send application'));
    }),
    Shot('saved', (t) => t.open(find.text('Saved'))),
    Shot('applications', (t) => t.tab(2)),
    Shot('application', (t) => _application(t, 'Backend Engineer')),
    Shot('offer', (t) => _application(t, 'Mobile Engineer')),
    Shot('compare_offers', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Compare offers'));
    }),
    Shot('interviews', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Interviews'));
    }),
    Shot('interview', (t) => t.open(find.textContaining('Parcelwise, video'))),
    Shot('add_interview', (t) async {
      await _application(t, 'Backend Engineer');
      await t.open(find.text('Add'));
    }),
    Shot('messages', (t) => t.tab(3)),
    Shot('chat', (t) async {
      await t.tab(3);
      await t.open(find.text('Sofia Brandt'));
    }),
    Shot('profile', (t) => t.tab(4)),
    Shot('profile_form', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Edit profile'));
    }),
    Shot('experience_form', (t) async {
      await t.tab(4);
      await t.open(find.textContaining(' to today'));
    }),
    Shot('skills', (t) async {
      await t.tab(4);
      await t.open(find.text('Edit'));
    }),
    Shot('documents', (t) async {
      await t.tab(4);
      await t.open(find.text('CVs and cover letters'));
    }),
    Shot('document_form', (t) async {
      await t.tab(4);
      await t.open(find.text('CVs and cover letters'));
      await t.open(find.text('Short and direct'));
    }),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('home_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
