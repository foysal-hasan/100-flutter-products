import 'dart:math';

import 'package:kidscount/core/core.dart';

import 'level.dart';
import 'skill.dart';

/// Shapes in the order of their index.
const shapeNames = [
  'circle',
  'square',
  'triangle',
  'star',
  'heart',
  'hexagon',
  'diamond',
  'oval',
];

/// What is shown above the answers.
sealed class Scene extends Equatable {
  const Scene();
  @override
  List<Object?> get props => const [];
}

class NoScene extends Scene {
  const NoScene();
}

/// [count] objects of one kind.
class ObjectsScene extends Scene {
  const ObjectsScene(this.count, this.object);
  final int count;
  final int object;
  @override
  List<Object?> get props => [count, object];
}

/// [first] objects and [second] more, or [second] of them crossed out.
class SumScene extends Scene {
  const SumScene(this.first, this.second, this.object, {this.isMinus = false});
  final int first;
  final int second;
  final int object;
  final bool isMinus;
  @override
  List<Object?> get props => [first, second, object, isMinus];
}

/// Numbers in a row; the missing one is null.
class RowScene extends Scene {
  const RowScene(this.numbers);
  final List<int?> numbers;
  @override
  List<Object?> get props => [numbers];
}

/// Shapes in a row, followed by a gap.
class PatternScene extends Scene {
  const PatternScene(this.shapes);
  final List<int> shapes;
  @override
  List<Object?> get props => [shapes];
}

/// A frame of ten with [filled] counters.
class TenFrameScene extends Scene {
  const TenFrameScene(this.filled);
  final int filled;
  @override
  List<Object?> get props => [filled];
}

/// How an answer is drawn.
enum AnswerStyle { number, shape, group }

class Question extends Equatable {
  const Question({
    required this.prompt,
    required this.scene,
    required this.style,
    required this.options,
    required this.answer,
    required this.summary,
    this.object = 0,
  });

  final String prompt;
  final Scene scene;
  final AnswerStyle style;

  /// Numbers, amounts, or indexes in [shapeNames].
  final List<int> options;
  final int answer;

  /// For the parents' list of tricky tasks, for example `3 + 4`.
  final String summary;

  /// Picture used for groups.
  final int object;

  @override
  List<Object?> get props => [prompt, scene, style, options, answer];
}

/// Number of different countable pictures.
const objectCount = 8;

/// Questions for [level]. Two in a row never have the same answer.
List<Question> buildQuestions(Level level, Random random, {int count = 5}) {
  final questions = <Question>[];
  while (questions.length < count) {
    var next = _build(level, random);
    for (
      var tries = 0;
      tries < 12 &&
          questions.isNotEmpty &&
          next.answer == questions.last.answer;
      tries++
    ) {
      next = _build(level, random);
    }
    questions.add(next);
  }
  return questions;
}

/// Between [low] and [high], both included.
int _between(Random random, int low, int high) =>
    low + random.nextInt(high - low + 1);

Question _build(Level level, Random random) {
  final object = random.nextInt(objectCount);
  final max = level.max;
  switch (level.skill) {
    case Skill.counting:
      final n = _between(random, max > 10 ? 8 : 1, max);
      return Question(
        prompt: 'How many?',
        scene: ObjectsScene(n, object),
        style: AnswerStyle.number,
        options: nearby(n, random, max: max),
        answer: n,
        summary: 'Count $n',
      );
    case Skill.shapes:
      final pool = [for (var i = 0; i < max.clamp(4, shapeNames.length); i++) i]
        ..shuffle(random);
      final options = pool.take(4).toList();
      final answer = options[random.nextInt(4)];
      return Question(
        prompt: 'Find the ${shapeNames[answer]}',
        scene: const NoScene(),
        style: AnswerStyle.shape,
        options: options,
        answer: answer,
        summary: 'Find the ${shapeNames[answer]}',
      );
    case Skill.compare:
      final a = _between(random, 1, max);
      var b = _between(random, 1, max);
      while (b == a) {
        b = _between(random, 1, max);
      }
      final wantsMore = random.nextBool();
      return Question(
        prompt: wantsMore ? 'Which has more?' : 'Which has fewer?',
        scene: const NoScene(),
        style: AnswerStyle.group,
        options: [a, b],
        answer: wantsMore ? (a > b ? a : b) : (a < b ? a : b),
        summary: '${wantsMore ? 'More' : 'Fewer'}: $a or $b',
        object: object,
      );
    case Skill.sequence:
      final start = _between(random, 1, max - 3);
      final gap = random.nextInt(4);
      final row = [for (var i = 0; i < 4; i++) start + i];
      final answer = row[gap];
      return Question(
        prompt: 'Which number is hiding?',
        scene: RowScene([
          for (final (i, n) in row.indexed) i == gap ? null : n,
        ]),
        style: AnswerStyle.number,
        options: nearby(
          answer,
          random,
          max: max + 2,
          avoid: {...row}..remove(answer),
        ),
        answer: answer,
        summary: 'Missing number $answer',
      );
    case Skill.patterns:
      const units = [
        [0, 1],
        [0, 1, 2],
        [0, 0, 1],
      ];
      final shapes = [for (var i = 0; i < shapeNames.length; i++) i]
        ..shuffle(random);
      final unit = units[level.variant % units.length];
      final length = unit.length * 2 + random.nextInt(unit.length);
      int at(int i) => shapes[unit[i % unit.length]];
      final answer = at(length);
      return Question(
        prompt: 'What comes next?',
        scene: PatternScene([for (var i = 0; i < length; i++) at(i)]),
        style: AnswerStyle.shape,
        options: shapes.take(3).toList()..shuffle(random),
        answer: answer,
        summary: 'Pattern of ${unit.length}: next is ${shapeNames[answer]}',
      );
    case Skill.adding:
      final sum = _between(random, 2, max);
      final a = _between(random, 1, sum - 1);
      return Question(
        prompt: 'How many together?',
        scene: SumScene(a, sum - a, object),
        style: AnswerStyle.number,
        options: nearby(sum, random, max: max),
        answer: sum,
        summary: '$a + ${sum - a}',
      );
    case Skill.takingAway:
      final all = _between(random, 2, max);
      final gone = _between(random, 1, all - 1);
      return Question(
        prompt: 'How many are left?',
        scene: SumScene(all, gone, object, isMinus: true),
        style: AnswerStyle.number,
        options: nearby(all - gone, random, max: max),
        answer: all - gone,
        summary: '$all - $gone',
      );
    case Skill.makeTen:
      final filled = _between(random, 1, 9);
      return Question(
        prompt: 'How many more to make 10?',
        scene: TenFrameScene(filled),
        style: AnswerStyle.number,
        options: nearby(10 - filled, random, max: 10),
        answer: 10 - filled,
        summary: '$filled + ? = 10',
      );
    case Skill.tracing || Skill.pairs:
      throw ArgumentError.value(level.skill, 'level', 'has no questions');
  }
}

/// The answer and three wrong numbers close to it, shuffled. All are from 0 to
/// [max], or slightly above when there is too little room.
List<int> nearby(
  int answer,
  Random random, {
  required int max,
  Set<int> avoid = const {},
}) {
  final others = <int>[];
  for (var reach = 1; others.length < 5 && reach < 12; reach++) {
    for (final n in [answer - reach, answer + reach]) {
      if (n >= (answer == 0 ? 0 : 1) &&
          (n <= max || reach > 4) &&
          !avoid.contains(n)) {
        others.add(n);
      }
    }
  }
  others.shuffle(random);
  return [answer, ...others.take(3)]..shuffle(random);
}
