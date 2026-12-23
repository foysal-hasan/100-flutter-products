import 'package:pantrypal/core/core.dart' show DateOnly;

import 'pantry_event.dart';
import 'pantry_item.dart';

/// One calendar month in cents.
typedef MonthTotals = ({DateTime month, int bought, int used, int wasted});

class PantryInsights {
  const PantryInsights({
    required this.months,
    required this.wasteByGroup,
    required this.wasteByReason,
    required this.mostWasted,
    required this.daysWithoutWaste,
  });

  factory PantryInsights.from(
    Iterable<PantryEvent> events,
    DateTime now, {
    int monthCount = 6,
  }) {
    final first = DateTime(now.year, now.month - monthCount + 1);
    final recent = events.where((e) => !e.at.isBefore(first)).toList();
    int total(DateTime month, EventKind kind) => recent
        .where(
          (e) =>
              e.kind == kind &&
              e.at.year == month.year &&
              e.at.month == month.month,
        )
        .fold(0, (sum, e) => sum + e.value);
    final wasted = recent.where((e) => e.kind == EventKind.wasted);
    Map<K, int> sumBy<K>(K Function(PantryEvent) key) {
      final sums = <K, int>{};
      for (final e in wasted) {
        sums.update(key(e), (v) => v + e.value, ifAbsent: () => e.value);
      }
      return Map.fromEntries(
        sums.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      );
    }

    final byName = sumBy((e) => e.itemName);
    final lastWaste = wasted.isEmpty
        ? first
        : wasted.map((e) => e.at).reduce((a, b) => a.isAfter(b) ? a : b);
    return PantryInsights(
      months: [
        for (var i = 0; i < monthCount; i++)
          () {
            final month = DateTime(first.year, first.month + i);
            return (
              month: month,
              bought: total(month, EventKind.bought),
              used: total(month, EventKind.used),
              wasted: total(month, EventKind.wasted),
            );
          }(),
      ],
      wasteByGroup: sumBy((e) => e.group),
      wasteByReason: sumBy((e) => e.reason),
      mostWasted: byName.entries.firstOrNull?.key,
      daysWithoutWaste: -daysUntil(lastWaste.dateOnly, now),
    );
  }

  final List<MonthTotals> months;
  final Map<FoodGroup, int> wasteByGroup;
  final Map<String, int> wasteByReason;
  final String? mostWasted;
  final int daysWithoutWaste;

  MonthTotals get thisMonth => months.last;
  int get wastedTotal => months.fold(0, (sum, m) => sum + m.wasted);

  /// Share of consumed food that ended in the bin, 0 to 1.
  double get wasteRate {
    final used = months.fold(0, (sum, m) => sum + m.used);
    return used + wastedTotal == 0 ? 0 : wastedTotal / (used + wastedTotal);
  }
}

/// How much of the monthly budget is gone and what is left per day.
class BudgetStatus {
  const BudgetStatus({
    required this.budget,
    required this.spent,
    required this.daysLeft,
  });

  factory BudgetStatus.of(int budget, int spent, DateTime now) => BudgetStatus(
    budget: budget,
    spent: spent,
    // Today counts as a remaining day.
    daysLeft: DateTime(now.year, now.month + 1, 0).day - now.day + 1,
  );

  final int budget;
  final int spent;
  final int daysLeft;

  int get left => budget - spent;
  bool get isOver => left < 0;
  int get perDay => isOver ? 0 : left ~/ daysLeft;
  double get ratio => budget == 0 ? 0 : spent / budget;
}
