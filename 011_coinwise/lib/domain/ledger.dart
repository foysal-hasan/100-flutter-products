import 'entry.dart';
import 'money.dart';
import 'period.dart';

/// Totals derived from a set of entries.
class Ledger {
  const Ledger(this.entries);

  final List<Entry> entries;

  Ledger within(Period period) => where((e) => period.contains(e.date));

  Ledger where(bool Function(Entry e) test) =>
      Ledger(entries.where(test).toList());

  double get income =>
      sumCents(entries.where((e) => e.isIncome).map((e) => e.amount));
  double get expense =>
      sumCents(entries.where((e) => !e.isIncome).map((e) => e.amount));
  double get net => cents(income - expense);

  double total({required bool income}) => income ? this.income : expense;

  /// Share of income kept, from 0 to 1.
  double get savingsRate => income <= 0 ? 0 : (net / income).clamp(0.0, 1.0);

  /// Totals per category id, largest first.
  List<MapEntry<String, double>> byCategory({bool income = false}) =>
      _group((e) => e.categoryId, income);

  /// Totals per merchant, largest first.
  List<MapEntry<String, double>> byMerchant({bool income = false}) =>
      _group((e) => e.title, income);

  /// Expenses per calendar day.
  Map<DateTime, double> get dailySpend {
    final totals = <DateTime, double>{};
    for (final e in entries.where((e) => !e.isIncome)) {
      final day = DateTime(e.date.year, e.date.month, e.date.day);
      totals[day] = cents((totals[day] ?? 0) + e.amount);
    }
    return totals;
  }

  /// Newest first.
  List<Entry> get latest =>
      [...entries]..sort((a, b) => b.date.compareTo(a.date));

  List<MapEntry<String, double>> _group(
    String Function(Entry e) key,
    bool income,
  ) {
    final totals = <String, double>{};
    for (final e in entries.where((e) => e.isIncome == income)) {
      totals[key(e)] = cents((totals[key(e)] ?? 0) + e.amount);
    }
    return totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
  }
}
