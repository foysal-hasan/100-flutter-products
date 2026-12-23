import 'package:courseway/app.dart';
import 'package:courseway/data/mappers.dart';
import 'package:courseway/data/mock_seed.dart';

import 'support/test_app.dart';

Future<void> _course(WidgetTester t, String title) async {
  await t.tab(1);
  await t.open(find.text(title));
}

Future<void> _quiz(WidgetTester t, {required int answers}) async {
  await _course(t, 'Everyday Negotiation');
  await t.open(find.text('Take the final quiz'));
  final quiz = courseFromJson(mockSeed['courses']![7]).quiz;
  for (final item in quiz.take(answers)) {
    await t.open(find.text(item.options[item.answer]));
  }
}

void main() => screenTour(
  name: 'courseway',
  seed: mockSeed,
  app: (services) => CoursewayApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_plan',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('onboarding_certificate', (t) async {
      await t.open(find.text('Continue'));
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('explore', (t) async {}),
    Shot('filters', (t) => t.open(find.byTooltip('Filter and sort'))),
    Shot('learning_path', (t) => t.open(find.text('From data to decisions'))),
    Shot('course_preview', (t) async {
      await t.enterText(find.byType(TextField), 'daylight');
      await settle(t);
      await t.open(find.text('Photography by Daylight'));
    }),
    Shot('course_progress', (t) => _course(t, 'Practical Python')),
    Shot('lesson', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('Continue learning'));
    }),
    Shot('lesson_check', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('Continue learning'));
      await t.open(find.text('None'));
    }),
    Shot('new_note', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('Continue learning'));
      await t.longPress(find.textContaining('A function gives a name'));
      await settle(t);
    }),
    Shot('project', (t) async {
      await _course(t, 'Calm Public Speaking');
      await t.open(find.text('Open the project'));
    }),
    Shot('quiz', (t) => _quiz(t, answers: 1)),
    Shot('quiz_result', (t) async {
      await _quiz(t, answers: 4);
      await t.open(find.text('Submit answers'));
    }),
    Shot('certificate', (t) async {
      await _course(t, 'Watercolour Foundations');
      await t.open(find.text('View certificate'));
    }),
    Shot('discussion', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('All questions'));
    }),
    Shot('question', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('All questions'));
      await t.open(find.text('When do I need range()?'));
    }),
    Shot('ask', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('All questions'));
      await t.open(find.text('Ask'));
      await t.enterText(
        find.byType(TextFormField).first,
        'Why do I get a KeyError?',
      );
    }),
    Shot('reviews', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('All reviews'));
    }),
    Shot('teacher', (t) async {
      await _course(t, 'Practical Python');
      await t.open(find.text('Marcus Obi'));
    }),
    Shot('my_learning', (t) => t.tab(1)),
    Shot('study_plan', (t) => t.tab(2)),
    Shot('study_rhythm', (t) async {
      await t.tab(2);
      await t.open(find.byTooltip('Change study days'));
    }),
    Shot('notebook', (t) => t.tab(3)),
    Shot('profile', (t) => t.tab(4)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').first)),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('explore_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
