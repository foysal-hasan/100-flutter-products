import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import 'expression.dart';

enum NumberBase {
  hex('HEX', 16),
  dec('DEC', 10),
  oct('OCT', 8),
  bin('BIN', 2);

  const NumberBase(this.label, this.radix);

  final String label;
  final int radix;

  bool accepts(String text) =>
      text.isNotEmpty && BigInt.tryParse(text, radix: radix) != null;

  /// Grouped for reading: four digits for hex and binary, three otherwise.
  String format(BigInt value) {
    final digits = value.abs().toRadixString(radix).toUpperCase();
    final size = this == hex || this == bin ? 4 : 3;
    final grouped = digits.replaceAllMapped(
      RegExp('.(?=(.{$size})+\$)'),
      (m) => '${m[0]} ',
    );
    return value.isNegative ? '−$grouped' : grouped;
  }
}

enum BitOperation {
  and('AND'),
  or('OR'),
  xor('XOR'),
  shiftLeft('A « B'),
  shiftRight('A » B');

  const BitOperation(this.label);

  final String label;

  /// Shifts are limited so a typo cannot build an enormous number.
  BigInt apply(BigInt a, BigInt b) => switch (this) {
    and => a & b,
    or => a | b,
    xor => a ^ b,
    shiftLeft => a << b.toInt().clamp(0, 64),
    shiftRight => a >> b.toInt().clamp(0, 64),
  };
}

class Statistics extends Equatable {
  const Statistics({
    required this.sorted,
    required this.sum,
    required this.mean,
    required this.median,
    required this.modes,
    required this.deviation,
  });

  /// Null without values.
  static Statistics? of(List<double> values) {
    if (values.isEmpty) return null;
    final sorted = [...values]..sort();
    final n = sorted.length;
    final sum = sorted.fold<double>(0, (a, b) => a + b);
    final mean = sum / n;
    final counts = <double, int>{};
    for (final v in sorted) {
      counts[v] = (counts[v] ?? 0) + 1;
    }
    final most = counts.values.reduce(math.max);
    final squares = sorted.fold<double>(
      0,
      (total, v) => total + (v - mean) * (v - mean),
    );
    return Statistics(
      sorted: sorted,
      sum: sum,
      mean: mean,
      median: n.isOdd
          ? sorted[n ~/ 2]
          : (sorted[n ~/ 2 - 1] + sorted[n ~/ 2]) / 2,
      // Every value appearing once means there is no mode.
      modes: most == 1
          ? const []
          : [
              for (final MapEntry(:key, :value) in counts.entries)
                if (value == most) key,
            ],
      deviation: n < 2 ? 0 : math.sqrt(squares / (n - 1)),
    );
  }

  final List<double> sorted;
  final double sum;
  final double mean;
  final double median;
  final List<double> modes;

  /// Sample standard deviation.
  final double deviation;

  @override
  List<Object?> get props => [sorted, sum, mean, median, modes, deviation];
}

/// Splits on spaces, commas, semicolons and new lines; ignores other text.
List<double> parseNumbers(String text) => [
  for (final part in text.split(RegExp(r'[\s,;]+')))
    if (double.tryParse(part.replaceAll('−', '-')) case final value?
        when value.isFinite)
      value,
];

class QuadraticSolution extends Equatable {
  const QuadraticSolution({
    required this.roots,
    required this.steps,
    this.vertex,
  });

  /// Solves ax² + bx + c = 0, including the linear and degenerate cases.
  factory QuadraticSolution.of(double a, double b, double c) {
    String n(double v) => formatResult(v).replaceFirst('-', '−');
    if (a == 0) {
      if (b == 0) {
        return QuadraticSolution(
          roots: const [],
          steps: [c == 0 ? 'True for every x' : 'No x makes this true'],
        );
      }
      return QuadraticSolution(
        roots: ['x = ${n(-c / b)}'],
        steps: ['Without x² this is a line', 'x = −c ÷ b'],
      );
    }
    final d = b * b - 4 * a * c;
    final steps = [
      'D = b² − 4ac = ${n(d)}',
      switch (d) {
        > 0 => 'D is positive: two solutions',
        0 => 'D is zero: one solution',
        _ => 'D is negative: two complex solutions',
      },
      'x = (−b ± √D) ÷ 2a',
    ];
    final vertex = (-b / (2 * a), c - b * b / (4 * a));
    if (d < 0) {
      final imaginary = n(math.sqrt(-d) / (2 * a.abs()));
      final real = n(-b / (2 * a));
      return QuadraticSolution(
        roots: ['x = $real + ${imaginary}i', 'x = $real − ${imaginary}i'],
        steps: steps,
        vertex: vertex,
      );
    }
    // Avoids losing digits when b² is much larger than 4ac.
    final q = -(b + (b < 0 ? -1 : 1) * math.sqrt(d)) / 2;
    final first = q / a;
    final second = q == 0 ? first : c / q;
    final roots = {n(first), n(second)};
    return QuadraticSolution(
      roots: [for (final root in roots) 'x = $root'],
      steps: steps,
      vertex: vertex,
    );
  }

  final List<String> roots;
  final List<String> steps;
  final (double, double)? vertex;

  @override
  List<Object?> get props => [roots, steps, vertex];
}

/// Whole days, weeks and calendar months between two dates.
({int days, int weekdays, int months, int extraDays}) dateSpan(
  DateTime a,
  DateTime b,
) {
  final start = a.isBefore(b) ? a : b;
  final end = a.isBefore(b) ? b : a;
  final from = DateTime.utc(start.year, start.month, start.day);
  final to = DateTime.utc(end.year, end.month, end.day);
  final days = to.difference(from).inDays;
  var weekdays = days ~/ 7 * 5;
  for (var i = 0; i < days % 7; i++) {
    if (from.add(Duration(days: i)).weekday <= 5) weekdays++;
  }
  // Clamps to the month's last day, so 31 Jan plus one month is 28 Feb.
  DateTime plusMonths(int n) {
    final last = DateTime.utc(from.year, from.month + n + 1, 0).day;
    return DateTime.utc(from.year, from.month + n, math.min(from.day, last));
  }

  var months = (to.year - from.year) * 12 + to.month - from.month;
  if (plusMonths(months).isAfter(to)) months--;
  return (
    days: days,
    weekdays: weekdays,
    months: months,
    extraDays: to.difference(plusMonths(months)).inDays,
  );
}
