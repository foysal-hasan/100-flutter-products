import 'dart:math';

import 'package:mathsprint/core/core.dart';

import 'skill.dart';

/// Problem generators that fit one mental-maths trick.
enum Drill {
  nearTen,
  makeTen,
  countUp,
  timesFive,
  timesNine,
  timesEleven,
  doubleDouble,
  splitTens,
  squareFive,
  swapPercent;

  Problem next(Random random) {
    int from(int low, int high) => low + random.nextInt(high - low + 1);
    switch (this) {
      case Drill.nearTen:
        final near = const [9, 19, 29, 39, 8, 18, 28][random.nextInt(7)];
        return ProblemFactory.addition(from(14, 89), near);
      case Drill.makeTen:
        final a = from(5, 9);
        return ProblemFactory.addition(a, from(11 - a, 9));
      case Drill.countUp:
        final start = from(3, 9) * 10 - from(1, 4);
        return ProblemFactory.subtraction(start + from(6, 19), start);
      case Drill.timesFive:
        return ProblemFactory.multiplication(from(6, 24) * 2, 5);
      case Drill.timesNine:
        return ProblemFactory.multiplication(from(6, 29), 9);
      case Drill.timesEleven:
        return ProblemFactory.multiplication(from(12, 89), 11);
      case Drill.doubleDouble:
        return ProblemFactory.multiplication(from(12, 49), 4);
      case Drill.splitTens:
        return ProblemFactory.multiplication(
          from(1, 6) * 10 + from(2, 8),
          from(3, 7),
        );
      case Drill.squareFive:
        final n = from(1, 9) * 10 + 5;
        return Problem(skill: Skill.squares, text: '$n²', answer: n * n);
      case Drill.swapPercent:
        final (percent, base) = const [
          (16, 25),
          (28, 25),
          (36, 25),
          (44, 25),
          (8, 50),
          (14, 50),
          (26, 50),
          (48, 50),
          (12, 75),
          (32, 75),
          (30, 10),
          (70, 10),
        ][random.nextInt(12)];
        return Problem(
          skill: Skill.percent,
          text: '$percent% of $base',
          answer: percent * base ~/ 100,
        );
    }
  }
}

class WorkedExample extends Equatable {
  const WorkedExample({
    required this.problem,
    required this.steps,
    required this.answer,
  });

  final String problem;
  final List<String> steps;
  final String answer;

  @override
  List<Object?> get props => [problem, steps, answer];
}

/// A mental-maths technique with worked examples.
class Trick extends Entity {
  const Trick({
    required this.id,
    required this.title,
    required this.skill,
    required this.summary,
    required this.why,
    required this.examples,
    required this.drill,
  });

  @override
  final String id;
  final String title;
  final Skill skill;
  final String summary;
  final String why;
  final List<WorkedExample> examples;
  final Drill drill;

  @override
  List<Object?> get props => [id, title, skill, summary, why, examples, drill];
}
