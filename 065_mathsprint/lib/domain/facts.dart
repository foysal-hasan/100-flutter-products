import 'dart:math';

import 'package:mathsprint/core/core.dart';

import 'run.dart';
import 'skill.dart';

enum FactState {
  unseen('Not tried'),
  weak('Needs work'),
  learning('Getting there'),
  fast('Fast');

  const FactState(this.label);

  final String label;
}

/// How well a player knows one times-table fact.
class FactStats extends Equatable {
  const FactStats({
    required this.a,
    required this.b,
    this.attempts = 0,
    this.misses = 0,
    this.recentMs = const [],
    this.lastWasRight = true,
  });

  static const _fastMs = 4000;

  final int a;
  final int b;
  final int attempts;
  final int misses;

  /// Times of the latest right answers, newest last.
  final List<int> recentMs;
  final bool lastWasRight;

  String get key => '${a}x$b';
  int get product => a * b;

  int? get averageMs => recentMs.isEmpty
      ? null
      : recentMs.reduce((x, y) => x + y) ~/ recentMs.length;

  /// Fast needs two right answers in under four seconds on average. A miss
  /// on the latest attempt always counts as weak.
  FactState get state => attempts == 0
      ? FactState.unseen
      : !lastWasRight || averageMs == null
      ? FactState.weak
      : recentMs.length >= 2 && averageMs! <= _fastMs
      ? FactState.fast
      : FactState.learning;

  @override
  List<Object?> get props => [a, b, attempts, misses, recentMs, lastWasRight];
}

/// All facts from 2 × 2 to 12 × 12, computed from finished runs.
class FactBook {
  FactBook(Iterable<Run> runs) {
    final ordered = runs.toList()..sort((a, b) => a.at.compareTo(b.at));
    final seen = <String, List<Answer>>{};
    for (final run in ordered) {
      for (final answer in run.answers) {
        final fact = answer.problem.fact;
        if (fact != null) seen.putIfAbsent(fact, () => []).add(answer);
      }
    }
    for (var a = 2; a <= 12; a++) {
      for (var b = a; b <= 12; b++) {
        final answers = seen['${a}x$b'] ?? const [];
        final right = [
          for (final x in answers)
            if (x.isCorrect) x.ms,
        ];
        _facts['${a}x$b'] = FactStats(
          a: a,
          b: b,
          attempts: answers.length,
          misses: answers.length - right.length,
          recentMs: right.skip(max(0, right.length - 3)).toList(),
          lastWasRight: answers.isEmpty || answers.last.isCorrect,
        );
      }
    }
  }

  final Map<String, FactStats> _facts = {};

  Iterable<FactStats> get all => _facts.values;

  FactStats of(int a, int b) => _facts['${min(a, b)}x${max(a, b)}']!;

  int count(FactState state) => all.where((f) => f.state == state).length;

  /// Facts of the [n] times table, from × 2 to × 12.
  List<FactStats> table(int n) => [for (var i = 2; i <= 12; i++) of(n, i)];

  /// Facts to train first: weak ones, then slow ones.
  List<FactStats> troubleSpots({int limit = 8}) {
    final open =
        all
            .where(
              (f) => f.state == FactState.weak || f.state == FactState.learning,
            )
            .toList()
          ..sort((x, y) {
            final byState = x.state.index.compareTo(y.state.index);
            if (byState != 0) return byState;
            return (y.averageMs ?? 1 << 30).compareTo(x.averageMs ?? 1 << 30);
          });
    return open.take(limit).toList();
  }

  /// Each fact once as multiplication and once as division, shuffled.
  static List<Problem> drill(List<FactStats> facts, Random random) => [
    for (final f in facts) ...[
      random.nextBool()
          ? ProblemFactory.multiplication(f.a, f.b)
          : ProblemFactory.multiplication(f.b, f.a),
      random.nextBool()
          ? ProblemFactory.division(f.product, f.a)
          : ProblemFactory.division(f.product, f.b),
    ],
  ]..shuffle(random);
}
