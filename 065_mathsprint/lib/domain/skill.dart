import 'dart:math';

import 'package:mathsprint/core/core.dart';

const maxLevel = 8;

enum Skill {
  addition('Addition', '+'),
  subtraction('Subtraction', '−'),
  multiplication('Multiplication', '×'),
  division('Division', '÷'),
  missing('Missing number', '?'),
  squares('Squares and roots', 'x²'),
  percent('Percentages', '%'),
  order('Order of operations', '( )');

  const Skill(this.label, this.symbol);

  final String label;
  final String symbol;

  static const basics = [addition, subtraction, multiplication, division];
}

/// A question with one whole-number answer.
class Problem extends Equatable {
  const Problem({
    required this.skill,
    required this.text,
    required this.answer,
    this.fact,
  });

  final Skill skill;
  final String text;
  final int answer;

  /// Times-table fact behind the problem, for example `7x8`.
  final String? fact;

  /// `7 × 8 = 56`, with the gap filled for missing-number problems.
  String get solved => text.contains('?')
      ? text.replaceFirst('?', '$answer')
      : '$text = $answer';

  @override
  List<Object?> get props => [skill, text, answer, fact];
}

/// Key of a times-table fact. 7 × 8 and 8 × 7 are the same fact.
String? factKey(int a, int b) =>
    a < 2 || b < 2 || a > 12 || b > 12 ? null : '${min(a, b)}x${max(a, b)}';

/// Creates problems. Answers are never negative and divisions never leave a
/// remainder.
class ProblemFactory {
  ProblemFactory(this._random);

  final Random _random;

  static const _sums = [10, 20, 50, 100, 200, 500, 1000, 2000];
  static const _factors = [
    (2, 5, 2, 10),
    (2, 9, 2, 10),
    (3, 12, 3, 12),
    (11, 20, 3, 9),
    (11, 30, 4, 12),
    (12, 50, 6, 12),
    (15, 60, 11, 20),
    (21, 99, 11, 29),
  ];
  static const _squares = [5, 10, 12, 15, 20, 25, 30, 40];
  static const _percents = [
    [10, 50],
    [10, 20, 50],
    [10, 20, 25, 50],
    [5, 10, 20, 25, 50],
    [5, 15, 20, 25, 75],
    [5, 15, 30, 40, 75],
    [12, 15, 35, 60, 80],
    [8, 12, 18, 35, 45, 65],
  ];

  int _between(int low, int high) => low + _random.nextInt(high - low + 1);

  Problem next(Skill skill, int level) {
    final i = level.clamp(1, maxLevel) - 1;
    return switch (skill) {
      Skill.addition => _add(i),
      Skill.subtraction => _subtract(i),
      Skill.multiplication => _multiply(i),
      Skill.division => _divide(i),
      Skill.missing => _missing(i),
      Skill.squares => _square(i),
      Skill.percent => _percent(i),
      Skill.order => _order(i),
    };
  }

  Problem _add(int i) {
    final top = _sums[i];
    final a = _between(max(1, top ~/ 8), top);
    return addition(a, _between(1, top));
  }

  Problem _subtract(int i) {
    final top = _sums[i];
    final a = _between(max(2, top ~/ 3), top);
    return subtraction(a, _between(1, a));
  }

  (int, int) _pair(int i) {
    final (a1, a2, b1, b2) = _factors[i];
    final a = _between(a1, a2);
    final b = _between(b1, b2);
    return _random.nextBool() ? (a, b) : (b, a);
  }

  Problem _multiply(int i) {
    final (a, b) = _pair(i);
    return multiplication(a, b);
  }

  Problem _divide(int i) {
    final (a, b) = _pair(i);
    return division(a * b, b);
  }

  Problem _missing(int i) {
    switch (_random.nextInt(3)) {
      case 0:
        final a = _between(1, _sums[i]);
        final gap = _between(1, _sums[i]);
        return _gap('$a + ? = ${a + gap}', gap);
      case 1:
        final a = _between(2, _sums[i]);
        final gap = _between(1, a);
        return _gap('$a − ? = ${a - gap}', gap);
      default:
        final (a, b) = _pair(i);
        return _gap('$a × ? = ${a * b}', b, factKey(a, b));
    }
  }

  Problem _gap(String text, int answer, [String? fact]) =>
      Problem(skill: Skill.missing, text: text, answer: answer, fact: fact);

  Problem _square(int i) {
    final n = _between(2, _squares[i]);
    return i > 0 && _random.nextInt(3) == 0
        ? Problem(
            skill: Skill.squares,
            text: 'root of ${n * n}',
            answer: n,
            fact: factKey(n, n),
          )
        : Problem(
            skill: Skill.squares,
            text: '$n²',
            answer: n * n,
            fact: factKey(n, n),
          );
  }

  Problem _percent(int i) {
    final choices = _percents[i];
    return percentage(
      choices[_random.nextInt(choices.length)],
      _between(1, 4 + i * 3),
    );
  }

  Problem _order(int i) {
    final small = 4 + i * 2;
    final a = _between(2, small);
    final b = _between(2, small);
    final c = _between(2, 4 + i);
    final taken = min(c, a * b);
    final (text, answer) = switch (_random.nextInt(i < 2 ? 2 : 4)) {
      0 => ('$a + $b × $c', a + b * c),
      1 => ('${b * c + a} − $b × $c', a),
      2 => ('($a + $b) × $c', (a + b) * c),
      _ => ('$a × $b − $taken', a * b - taken),
    };
    return Problem(skill: Skill.order, text: text, answer: answer);
  }

  static Problem addition(int a, int b) =>
      Problem(skill: Skill.addition, text: '$a + $b', answer: a + b);

  /// Expects [a] to be at least [b].
  static Problem subtraction(int a, int b) =>
      Problem(skill: Skill.subtraction, text: '$a − $b', answer: a - b);

  static Problem multiplication(int a, int b) => Problem(
    skill: Skill.multiplication,
    text: '$a × $b',
    answer: a * b,
    fact: factKey(a, b),
  );

  /// Expects [a] to be a multiple of [b].
  static Problem division(int a, int b) => Problem(
    skill: Skill.division,
    text: '$a ÷ $b',
    answer: a ~/ b,
    fact: factKey(a ~/ b, b),
  );

  /// [percent] of the [step]-th number that gives a whole result.
  static Problem percentage(int percent, int step) {
    final base = 100 ~/ percent.gcd(100) * step;
    return Problem(
      skill: Skill.percent,
      text: '$percent% of $base',
      answer: base * percent ~/ 100,
    );
  }

  /// Three different wrong options close to the answer, plus the answer.
  List<int> options(Problem problem) {
    final right = problem.answer;
    final wrong = <int>{};
    final spread = max(3, right ~/ 10);
    final candidates = [
      right + 1,
      right - 1,
      right + 10,
      right - 10,
      right + 2,
      right - 2,
      right + spread,
      right - spread,
      right + 3,
      right + 4,
    ].where((n) => n >= 0 && n != right).toSet().toList()..shuffle(_random);
    wrong.addAll(candidates.take(3));
    return [right, ...wrong]..shuffle(_random);
  }
}
