import 'package:quizarena/app.dart';
import 'package:quizarena/data/mappers.dart';
import 'package:quizarena/data/mock_seed.dart';
import 'package:quizarena/presentation/widgets/game_controls.dart';

import 'support/test_app.dart';

/// Answers the question on screen. Set [right] to false for a miss.
Future<void> _answer(WidgetTester t, {bool right = true}) async {
  final questions = [
    ...mockSeed['questions']!,
    for (final quiz in mockSeed['quizzes']!)
      ...(quiz['questions'] as List).cast<Json>(),
  ].map(questionFromJson);
  final question = questions.firstWhere(
    (q) => find.text(q.text).evaluate().isNotEmpty,
  );
  final option = question.options[(question.answer + (right ? 0 : 1)) % 4];
  await t.open(find.widgetWithText(AnswerTile, option));
}

Future<void> _playDaily(WidgetTester t, int count) async {
  await t.open(find.text('Play today'));
  for (var i = 0; i < count; i++) {
    await _answer(t, right: i != 2);
    await t.open(find.text('Next'));
  }
}

void main() => screenTour(
  name: 'quizarena',
  seed: mockSeed,
  app: (services) => QuizArenaApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_duels',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('sign_in', (t) => t.open(find.text('Skip')), signedIn: false),
    Shot('sign_up', (t) async {
      await t.open(find.text('Skip'));
      await t.open(find.textContaining('Create an account'));
    }, signedIn: false),
    Shot('arena', (t) async {}),
    Shot('question', (t) => _playDaily(t, 3)),
    Shot('answer', (t) async {
      await _playDaily(t, 1);
      await _answer(t);
    }),
    Shot('result', (t) => _playDaily(t, 7)),
    Shot('survival', (t) async {
      await t.open(find.text('Survival'));
      await _answer(t, right: false);
      await t.open(find.text('Next'));
      await t.open(find.textContaining('50:50'));
    }),
    Shot('category', (t) => t.open(find.text('Geography'))),
    Shot('daily_calendar', (t) => t.open(find.text('Calendar'))),
    Shot('duels', (t) => t.tab(1)),
    Shot('duel_your_turn', (t) async {
      await t.tab(1);
      await t.open(find.text('Your turn').first);
    }),
    Shot('duel_result', (t) async {
      await t.tab(1);
      await t.open(find.text('Theo Lindqvist').first);
    }),
    Shot('new_duel', (t) async {
      await t.tab(1);
      await t.open(find.text('New duel'));
      await t.open(find.text('Anika Rao'));
    }),
    Shot('ranks', (t) => t.tab(2)),
    Shot('player', (t) async {
      await t.tab(2);
      await t.open(find.text('Anika Rao'));
    }),
    Shot('studio', (t) => t.tab(3)),
    Shot('quiz_detail', (t) async {
      await t.tab(3);
      await t.open(find.text('Office coffee break'));
    }),
    Shot('quiz_editor', (t) async {
      await t.tab(3);
      await t.open(find.text('Office coffee break'));
      await t.open(find.byTooltip('Edit quiz'));
    }),
    Shot('question_editor', (t) async {
      await t.tab(3);
      await t.open(find.text('Map nerds only'));
      await t.open(find.byTooltip('Edit quiz'));
      await t.open(find.text('What is the capital of Slovenia?'));
    }),
    Shot('profile', (t) => t.tab(4)),
    Shot('medals', (t) async {
      await t.tab(4);
      await t.open(find.text('See all'));
    }),
    Shot('history', (t) async {
      await t.tab(4);
      await t.open(find.text('All games'));
    }),
    Shot('saved_questions', (t) async {
      await t.tab(4);
      await t.open(find.text('4 saved'));
    }),
    Shot('shop', (t) => t.open(find.byTooltip('Shop').first)),
    Shot('inbox', (t) => t.open(find.byTooltip('Inbox').first)),
    Shot('settings', (t) async {
      await t.tab(4);
      await t.open(find.byTooltip('Settings'));
    }),
    Shot('arena_light', (t) async {}, mode: ThemeMode.light),
  ],
);
