import 'dart:math';

import 'package:kidscount/app.dart';
import 'package:kidscount/data/mock_seed.dart';
import 'package:kidscount/domain/family_settings.dart';
import 'package:kidscount/domain/level.dart';
import 'package:kidscount/domain/pairs.dart';
import 'package:kidscount/domain/parent_gate.dart';
import 'package:kidscount/domain/question.dart';
import 'package:kidscount/domain/session.dart';
import 'package:kidscount/domain/skill.dart';
import 'package:kidscount/domain/sticker.dart';
import 'package:kidscount/domain/tracing.dart';

import 'support/test_app.dart';

Session _session(
  int correct, {
  int day = 1,
  String? levelId,
  Skill skill = Skill.counting,
  int seconds = 60,
}) => Session(
  id: '$day$correct$levelId',
  playerId: 'p',
  levelId: levelId,
  skill: skill,
  correct: correct,
  total: 5,
  seconds: seconds,
  playedAt: DateTime(2026, 3, day, 10),
);

Level _level(int number, {Skill skill = Skill.counting, int max = 10}) => Level(
  id: 'l$number',
  number: number,
  world: World.meadow,
  skill: skill,
  max: max,
);

Future<void> _launch(WidgetTester tester) async {
  tester.view
    ..physicalSize = const Size(780, 1688)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await pumpTestApp(
    tester,
    name: 'kidscount',
    seed: mockSeed,
    app: (s) => KidscountApp(services: s),
  );
}

/// Reads the multiplication and types the product.
Future<void> _passGate(WidgetTester tester) async {
  final task = tester
      .widgetList<Text>(find.textContaining(' x '))
      .first
      .data!
      .split(' x ')
      .map(int.parse);
  for (final digit in '${task.first * task.last}'.split('')) {
    await tester.tap(find.widgetWithText(OutlinedButton, digit));
    await tester.pump();
  }
  await tester.tap(find.text('OK'));
  await settle(tester);
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

void main() {
  smokeTest(
    name: 'kidscount',
    seed: mockSeed,
    app: (s) => KidscountApp(services: s),
  );

  test('stars follow accuracy and finishing always earns one', () {
    expect([5, 3, 0].map((c) => _session(c).stars), [3, 2, 1]);
    expect(accuracy([_session(5), _session(0)]), 0.5);
    expect(accuracy([]), 0);
  });

  test('mastery looks at the last five games only', () {
    expect(masteryOf([]), Mastery.untouched);
    expect(masteryOf([_session(5)]), Mastery.practising);
    expect(masteryOf([_session(2)]), Mastery.exploring);
    expect(
      masteryOf([
        for (var d = 1; d <= 4; d++) _session(0, day: d),
        for (var d = 5; d <= 9; d++) _session(5, day: d),
      ]),
      Mastery.confident,
    );
  });

  group('map', () {
    final levels = [_level(1), _level(2), _level(3)];

    test('levels open one after the other and keep the best stars', () {
      final best = bestStars([
        _session(5, levelId: 'l1'),
        _session(1, day: 2, levelId: 'l1'),
        _session(5, day: 3),
      ]);
      expect(best, {'l1': 3});
      expect(levels.map((l) => isUnlocked(l, levels, best)), [
        true,
        true,
        false,
      ]);
      expect(currentLevel(levels, best)?.id, 'l2');
      expect(currentLevel(levels, {'l1': 1, 'l2': 1, 'l3': 1})?.id, 'l3');
    });

    test('practice uses the hardest open level of a skill', () {
      expect(practiceLevel(Skill.counting, levels, {'l1': 2})?.id, 'l2');
      expect(practiceLevel(Skill.shapes, levels, const {}), isNull);
    });
  });

  group('questions', () {
    final playable = [
      for (final s in Skill.values)
        if (s != Skill.tracing && s != Skill.pairs) s,
    ];

    for (final skill in playable) {
      test('${skill.name} are solvable and correct', () {
        for (var seed = 0; seed < 60; seed++) {
          for (final max in [5, 10]) {
            final questions = buildQuestions(
              _level(1, skill: skill, max: max),
              Random(seed),
              count: 6,
            );
            expect(questions, hasLength(6));
            for (final q in questions) {
              expect(q.options.toSet(), hasLength(q.options.length));
              expect(q.options.where((o) => o == q.answer), hasLength(1));
              switch (q.scene) {
                case SumScene(:final first, :final second, :final isMinus):
                  expect(isMinus ? first - second : first + second, q.answer);
                  expect(first, lessThanOrEqualTo(max));
                case ObjectsScene(:final count):
                  expect(count, q.answer);
                case TenFrameScene(:final filled):
                  expect(filled + q.answer, 10);
                case RowScene(:final numbers):
                  final gap = numbers.indexOf(null);
                  final known = numbers.indexWhere((n) => n != null);
                  expect(numbers[known]! + gap - known, q.answer);
                case PatternScene(:final shapes):
                  expect(q.options, contains(shapes.first));
                case NoScene():
                  break;
              }
            }
          }
        }
      });
    }

    test('wrong numbers stay near the answer', () {
      for (var answer = 1; answer <= 10; answer++) {
        final options = nearby(answer, Random(answer), max: 10);
        expect(options, hasLength(4));
        expect(options.every((o) => o >= 1 && (o - answer).abs() <= 5), isTrue);
      }
    });
  });

  group('tracing', () {
    test('every numeral can be written along its strokes', () {
      for (final numeral in numeralStrokes.keys) {
        final tracer = NumeralTracer(numeral);
        for (final stroke in [...tracer.strokes]) {
          for (final spot in stroke) {
            tracer.touch(spot.x, spot.y);
          }
        }
        expect(tracer.isDone, isTrue, reason: '$numeral');
        expect(tracer.isNeat, isTrue);
      }
    });

    test('ignores the wrong direction, jumps and scribbles', () {
      final tracer = NumeralTracer(7);
      for (final spot in tracer.strokes.first.reversed.take(20)) {
        tracer.touch(spot.x, spot.y);
      }
      expect(tracer.reached, 0);
      for (var i = 0; i < 20; i++) {
        tracer.touch(0.05, 0.95);
      }
      expect(tracer.reached, 0);
      expect(tracer.isNeat, isFalse);
    });
  });

  test('pairs stay open when they match and forgive normal misses', () {
    final game = PairsGame(pairs: 3, max: 5, random: Random(1));
    int partner(int i) => [
      for (var k = 0; k < 6; k++)
        if (k != i && game.cards[k].value == game.cards[i].value) k,
    ].single;
    final other = [
      for (var k = 1; k < 6; k++) k,
    ].firstWhere((k) => k != partner(0));
    expect(game.flip(0), isNull);
    expect(game.flip(other), isFalse);
    expect(game.flip(partner(0)), isNull, reason: 'two cards are open');
    game.closeMismatch();
    expect(game.flip(0), isNull);
    expect(game.flip(partner(0)), isTrue);
    expect(game.isFaceUp(0), isTrue);
    expect(game.correct, 3);
    game.misses = 5;
    expect(game.correct, 1);
  });

  group('time limit', () {
    final now = DateTime(2026, 3, 10, 18);
    const settings = FamilySettings();

    test('counts down and never goes below zero', () {
      expect(settings.secondsLeft(0, now), 1200);
      expect(settings.secondsLeft(5000, now), 0);
      expect(
        const FamilySettings(dailyMinutes: 0).secondsLeft(5000, now),
        isNull,
      );
    });

    test('extra minutes are full and end with the day', () {
      final extended = settings.withExtra(10, 25 * 60, now);
      expect(extended.secondsLeft(25 * 60, now), 600);
      expect(extended.secondsLeft(20 * 60, DateTime(2026, 3, 11)), 0);
    });
  });

  test('stars are spent on stickers', () {
    OwnedSticker owned(String id) =>
        OwnedSticker(id: id, playerId: 'p', stickerId: id);
    expect(starsLeft(20, [owned('sun'), owned('rocket')]), 5);
    expect(owned('sun').placedAt(2, -1).x, 0.94);
    expect(owned('sun').placedAt(0.5, 0.5).inBox.isPlaced, isFalse);
  });

  test('the parental gate changes its task and pauses after three misses', () {
    var now = DateTime(2026);
    final gate = ParentGate(Random(4), clock: () => now);
    for (var i = 0; i < 3; i++) {
      expect(gate.secondsLocked, 0);
      expect(gate.open(1), isFalse);
    }
    expect(gate.secondsLocked, 30);
    expect(gate.open(gate.first * gate.second), isFalse);
    now = now.add(const Duration(seconds: 31));
    expect(gate.first * gate.second, greaterThanOrEqualTo(36));
    expect(gate.open(gate.first * gate.second), isTrue);
  });

  testWidgets('a level is played to the end and earns stars', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Mia'));
    await tester.tab(1);
    await tester.open(find.text('Count'));
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const ValueKey('answer')));
      await tester.pump(const Duration(milliseconds: 1200));
      await settle(tester);
    }
    expect(find.text('Super!'), findsOneWidget);
    await tester.open(find.text('Done'));
    expect(find.text('Count'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('parents pass the gate, children do not', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Mia'));
    await tester.open(find.byTooltip('For parents'));
    await tester.tap(find.widgetWithText(OutlinedButton, '1'));
    await tester.pump();
    await tester.open(find.text('OK'));
    expect(find.text('Not right. Here is a new one.'), findsOneWidget);
    await _passGate(tester);
    expect(find.text('For parents'), findsOneWidget);
    await _finish(tester);
  });

  testWidgets('buying a sticker puts it into the box', (tester) async {
    await _launch(tester);
    await tester.open(find.text('Mia'));
    await tester.tab(2);
    await tester.open(find.text('Sticker shop'));
    await tester.open(find.bySemanticsLabel(RegExp('Balloon')));
    await tester.open(find.byTooltip('Yes'));
    await tester.pageBack();
    await settle(tester);
    expect(find.bySemanticsLabel(RegExp('Place balloon')), findsOneWidget);
    await _finish(tester);
  });
}
