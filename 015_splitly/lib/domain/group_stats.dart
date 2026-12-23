import 'group.dart';

/// Spending figures of one group. Payments between members do not count.
class GroupStats {
  const GroupStats(this.expenses);

  final List<Expense> expenses;

  int get total => expenses.fold(0, (s, e) => s + e.total);

  /// Cents per category, largest first.
  List<MapEntry<ExpenseCategory, int>> get byCategory {
    final totals = <ExpenseCategory, int>{};
    for (final e in expenses) {
      totals[e.category] = (totals[e.category] ?? 0) + e.total;
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }

  /// What each person paid up front and what they consumed.
  Map<String, ({int paid, int share})> get byPerson {
    final result = <String, ({int paid, int share})>{};
    void add(String id, {int paid = 0, int share = 0}) {
      final old = result[id] ?? (paid: 0, share: 0);
      result[id] = (paid: old.paid + paid, share: old.share + share);
    }

    for (final e in expenses) {
      e.paidBy.forEach((id, cents) => add(id, paid: cents));
      e.shares.forEach((id, cents) => add(id, share: cents));
    }
    return result;
  }

  Expense? get largest => expenses.isEmpty
      ? null
      : expenses.reduce((a, b) => b.total > a.total ? b : a);

  /// Days from the first to the last expense, both included.
  int get days {
    if (expenses.isEmpty) return 0;
    final dates = [
      for (final e in expenses)
        DateTime.utc(e.date.year, e.date.month, e.date.day),
    ]..sort();
    return dates.last.difference(dates.first).inDays + 1;
  }

  int get perDay => days == 0 ? 0 : (total / days).round();

  /// Cents per month for the [count] months ending with [last], oldest first.
  List<(DateTime, int)> monthly(DateTime last, {int count = 6}) => [
    for (var i = count - 1; i >= 0; i--)
      () {
        final month = DateTime(last.year, last.month - i);
        return (
          month,
          expenses
              .where(
                (e) => e.date.year == month.year && e.date.month == month.month,
              )
              .fold<int>(0, (s, e) => s + e.total),
        );
      }(),
  ];
}
