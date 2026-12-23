import 'package:lingoleap/app.dart';
import 'package:lingoleap/data/mock_seed.dart';
import 'package:lingoleap/presentation/widgets/chunky.dart';

import 'support/test_app.dart';

Future<void> _startLesson(WidgetTester t) async {
  await t.open(find.byIcon(Icons.shopping_bag_rounded));
  await t.open(find.text('Start lesson'));
}

/// Answers the choice exercise on screen, then continues.
Future<void> _choose(WidgetTester t, String answer) async {
  await t.open(find.text(answer));
  await t.tap(find.text('Check'));
  await settle(t);
}

Future<void> _continue(WidgetTester t) async {
  await t.tap(find.text('Continue'));
  await settle(t);
}

Future<void> _toMatching(WidgetTester t) async {
  await _startLesson(t);
  for (final answer in ['la camisa', 'shoe', 'el precio', 'money', 'barato']) {
    await _choose(t, answer);
    await _continue(t);
  }
}

Future<void> _solveMatching(WidgetTester t) async {
  for (final (spanish, english) in [
    ('camisa', 'shirt'),
    ('zapato', 'shoe'),
    ('precio', 'price'),
    ('dinero', 'money'),
  ]) {
    await t.open(find.widgetWithText(OptionTile, spanish));
    await t.open(find.widgetWithText(OptionTile, english));
  }
}

void main() => screenTour(
  name: 'lingoleap',
  seed: mockSeed,
  app: (services) => LingoLeapApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_memory',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('learn', (t) async {}),
    Shot(
      'lesson_preview',
      (t) => t.open(find.byIcon(Icons.shopping_bag_rounded)),
    ),
    Shot('exercise_choice', (t) async {
      await _startLesson(t);
      await _choose(t, 'la camisa');
    }),
    Shot('exercise_match', (t) async {
      await _toMatching(t);
      await t.open(find.widgetWithText(OptionTile, 'camisa'));
      await t.open(find.widgetWithText(OptionTile, 'shirt'));
      await t.open(find.widgetWithText(OptionTile, 'precio'));
    }),
    Shot('exercise_word_bank', (t) async {
      await _toMatching(t);
      await _solveMatching(t);
      await _continue(t);
      await _choose(t, 'camisa');
      await _continue(t);
      await t.open(find.widgetWithText(OptionTile, 'este'));
      await t.open(find.widgetWithText(OptionTile, 'zapato'));
    }),
    Shot('unit_guide', (t) => t.open(find.byTooltip('Guide for unit 1'))),
    Shot('daily_quests', (t) => t.open(find.textContaining('daily quests'))),
    Shot('practise', (t) => t.tab(1)),
    Shot('story', (t) async {
      await t.tab(1);
      await t.open(find.text('Dos cafés'));
      for (var i = 0; i < 4; i++) {
        await t.open(find.text('Next line'));
      }
      await t.open(find.textContaining('Un café con leche'));
    }),
    Shot('session_summary', (t) async {
      await t.tab(1);
      await t.open(find.text('El perro de Lucía'));
      for (var i = 0; i < 7; i++) {
        await t.open(find.text('Next line'));
      }
      for (final answer in ['In the park', 'Bread and cheese', 'He sleeps']) {
        await t.open(find.text(answer));
      }
      await t.open(find.text('Finish story'));
    }),
    Shot('words', (t) => t.tab(2)),
    Shot('word_detail', (t) async {
      await t.tab(2);
      await t.open(find.text('water'));
    }),
    Shot('league', (t) => t.tab(3)),
    Shot('profile', (t) => t.tab(4)),
    Shot('medals', (t) async {
      await t.tab(4);
      await t.open(find.text('See all'));
    }),
    Shot('history', (t) async {
      await t.tab(4);
      await t.open(find.text('History'));
    }),
    Shot('session_detail', (t) async {
      await t.tab(4);
      await t.open(find.text('History'));
      await t.open(find.text('Transport'));
    }),
    Shot(
      'streak',
      (t) => t.open(find.byIcon(Icons.local_fire_department_rounded).first),
    ),
    Shot('shop', (t) => t.open(find.byIcon(Icons.diamond_rounded).first)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').first)),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('learn_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
