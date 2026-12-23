import 'package:mathsprint/app.dart';
import 'package:mathsprint/data/mock_seed.dart';
import 'package:mathsprint/domain/daily.dart';
import 'package:mathsprint/domain/skill.dart';

import 'support/test_app.dart';

Future<void> _type(WidgetTester t, int number) async {
  for (final digit in '$number'.split('')) {
    await t.tap(find.byKey(ValueKey('digit_$digit')));
    await t.pump(const Duration(milliseconds: 100));
  }
}

int _product(Finder finder) => RegExp(r'\d+')
    .allMatches((finder.evaluate().first.widget as Text).data!)
    .map((m) => int.parse(m.group(0)!))
    .reduce((a, b) => a * b);

/// Solves the first [count] problems of today's set, missing number 5.
Future<void> _daily(WidgetTester t, int count) async {
  await t.open(find.text('Start today\'s set'));
  await t.pump(const Duration(seconds: 1));
  final List<Problem> problems = dailySet(DateTime.now());
  for (final (i, problem) in problems.take(count).indexed) {
    for (var tick = 0; tick < 14 + i * 5 % 17; tick++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    // One digit off, but just as long.
    final off = problem.answer % 10 == 9 ? -1 : 1;
    await _type(t, problem.answer + (i == 4 ? off : 0));
  }
}

void main() => screenTour(
  name: 'mathsprint',
  seed: mockSeed,
  app: (services) => MathSprintApp(services: services),
  shots: [
    Shot('onboarding', (t) async {}, signedIn: false),
    Shot(
      'onboarding_tables',
      (t) => t.open(find.text('Continue')),
      signedIn: false,
    ),
    Shot('onboarding_duel', (t) async {
      await t.open(find.text('Continue'));
      await t.open(find.text('Continue'));
    }, signedIn: false),
    Shot('train', (t) async {}),
    Shot('skill', (t) => t.open(find.text('Multiplication'))),
    Shot('sprint', (t) async {
      await t.open(find.text('Multiplication'));
      await t.open(find.text('Sprint, 60 s'));
      await t.pump(const Duration(seconds: 1));
      for (var i = 0; i < 6; i++) {
        for (var tick = 0; tick < 24; tick++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        await _type(t, _product(find.textContaining(RegExp(r'× \d+ = $'))));
      }
    }),
    Shot('daily_set', (t) => _daily(t, 9)),
    Shot('result', (t) => _daily(t, 20)),
    Shot('tables', (t) => t.tab(1)),
    Shot('table', (t) async {
      await t.tab(1);
      await t.open(find.text('× 7'));
    }),
    Shot('fact', (t) async {
      await t.tab(1);
      await t.open(find.text('× 7'));
      await t.open(find.text('8 × 7 = 56'));
    }),
    Shot('tricks', (t) => t.tab(2)),
    Shot('trick', (t) async {
      await t.tab(2);
      await t.open(find.text('Times 11: add the digits'));
    }),
    Shot('mix_editor', (t) => t.open(find.byTooltip('Edit Shopping maths'))),
    Shot('worksheet', (t) => t.open(find.text('Worksheet'))),
    Shot('duel_setup', (t) => t.open(find.text('Duel'))),
    Shot('duel', (t) async {
      await t.open(find.text('Duel'));
      await t.open(find.text('Start duel'));
      for (var i = 0; i < 5; i++) {
        final side = find.byType(FittedBox);
        final problem = find.descendant(
          of: side,
          matching: find.textContaining(RegExp(r'^\d+ × \d+$')),
        );
        final picked = i == 3 ? problem.first : problem.last;
        final answer = find.text('${_product(picked)}');
        await t.tap(i == 3 ? answer.first : answer.last);
        await settle(t);
      }
    }),
    Shot('progress', (t) => t.tab(3)),
    Shot('awards', (t) async {
      await t.tab(3);
      await t.open(find.text('See all'));
    }),
    Shot('history', (t) async {
      await t.tab(3);
      await t.open(find.text('History'));
    }),
    Shot('players', (t) => t.open(find.byTooltip('Players').first)),
    Shot('player_form', (t) async {
      await t.open(find.byTooltip('Players').first);
      await t.open(find.byTooltip('Edit Mia'));
    }),
    // The app has no accounts, so settings are shown without one.
    Shot('settings', (t) async {
      await t.open(find.text('Skip'));
      await t.tab(3);
      await t.open(find.byTooltip('Settings'));
    }, signedIn: false),
    Shot('train_dark', (t) async {}, mode: ThemeMode.dark),
  ],
);
