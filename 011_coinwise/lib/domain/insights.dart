import 'ledger.dart';
import 'money.dart';
import 'period.dart';

/// Change in one category between two comparable stretches of time.
class CategoryChange {
  const CategoryChange(this.categoryId, this.before, this.now);

  final String categoryId;
  final double before;
  final double now;

  double get delta => cents(now - before);
}

/// Comparison of a period with the previous one up to the same day, so a half
/// finished month is not compared with a full one.
class PeriodComparison {
  PeriodComparison(Ledger ledger, Period period, DateTime now)
    : current = ledger.within(period),
      previous = _upTo(ledger, period, now);

  final Ledger current;
  final Ledger previous;

  static Ledger _upTo(Ledger ledger, Period period, DateTime now) {
    final before = period.shift(-1);
    final elapsed = period.elapsedDays(now);
    if (elapsed >= period.days) return ledger.within(before);
    final cutoff = DateTime(
      before.start.year,
      before.start.month,
      before.start.day + elapsed,
    );
    return ledger.within(before).where((e) => e.date.isBefore(cutoff));
  }

  double delta({required bool income}) =>
      cents(current.total(income: income) - previous.total(income: income));

  /// Categories that moved by at least [threshold], biggest move first.
  List<CategoryChange> movers({required bool income, double threshold = 10}) {
    final before = Map.fromEntries(previous.byCategory(income: income));
    final after = Map.fromEntries(current.byCategory(income: income));
    return [
        for (final id in {...before.keys, ...after.keys})
          CategoryChange(id, before[id] ?? 0, after[id] ?? 0),
      ].where((c) => c.delta.abs() >= threshold).toList()
      ..sort((a, b) => b.delta.abs().compareTo(a.delta.abs()));
  }
}

/// Average expense per weekday, Monday first, over the days in [ledger].
/// Recurring bills are left out because their weekday is not a habit.
List<double> weekdayAverages(Ledger ledger) {
  final spend = ledger.where((e) => e.ruleId == null).dailySpend;
  if (spend.isEmpty) return List.filled(7, 0);
  final days = spend.keys.toList()..sort();
  final totals = List<double>.filled(7, 0);
  final counts = List<int>.filled(7, 0);
  for (
    var day = days.first;
    !day.isAfter(days.last);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    totals[day.weekday - 1] += spend[day] ?? 0;
    counts[day.weekday - 1]++;
  }
  return [
    for (var i = 0; i < 7; i++)
      counts[i] == 0 ? 0 : cents(totals[i] / counts[i]),
  ];
}
