import 'package:fuelmate/core/core.dart';

import 'fuel.dart';
import 'service.dart';

enum CostCategory {
  fuel('Fuel'),
  service('Service'),
  insurance('Insurance'),
  tax('Tax'),
  tyres('Tyres'),
  parking('Parking'),
  toll('Tolls'),
  wash('Car wash'),
  other('Other');

  const CostCategory(this.label);

  final String label;

  /// Categories a person can log by hand; the first two come from other forms.
  static List<CostCategory> get manual => values.skip(2).toList();
}

class Expense extends Entity {
  const Expense({
    required this.id,
    required this.vehicleId,
    required this.category,
    required this.cents,
    required this.date,
    this.note = '',
  });

  @override
  final String id;
  final String vehicleId;
  final CostCategory category;
  final int cents;
  final DateTime date;
  final String note;

  @override
  List<Object?> get props => [id, vehicleId, category, cents, date, note];
}

typedef Cost = ({DateTime date, int cents, CostCategory category});

/// Every cost of one vehicle, from fuel, service visits and expenses.
List<Cost> costsOf({
  required String vehicleId,
  required Iterable<FillUp> fills,
  required Iterable<ServiceRecord> records,
  required Iterable<Expense> expenses,
}) => [
  for (final f in fills)
    if (f.vehicleId == vehicleId)
      (date: f.date, cents: f.totalCents, category: CostCategory.fuel),
  for (final r in records)
    if (r.vehicleId == vehicleId)
      (date: r.date, cents: r.cents, category: CostCategory.service),
  for (final e in expenses)
    if (e.vehicleId == vehicleId)
      (date: e.date, cents: e.cents, category: e.category),
];

int totalOf(Iterable<Cost> costs) =>
    costs.fold(0, (sum, cost) => sum + cost.cents);

/// Total per calendar month, oldest first, ending with the month of [now].
List<(DateTime, int)> monthlyTotals(
  Iterable<Cost> costs,
  DateTime now, {
  int months = 6,
}) => [
  for (var back = months - 1; back >= 0; back--)
    (
      DateTime(now.year, now.month - back),
      totalOf(
        costs.where(
          (c) =>
              DateTime(c.date.year, c.date.month) ==
              DateTime(now.year, now.month - back),
        ),
      ),
    ),
];

/// Total per category, largest first.
Map<CostCategory, int> byCategory(Iterable<Cost> costs) {
  final totals = <CostCategory, int>{};
  for (final cost in costs) {
    totals.update(
      cost.category,
      (v) => v + cost.cents,
      ifAbsent: () => cost.cents,
    );
  }
  return Map.fromEntries(
    totals.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
  );
}

enum BudgetLevel { none, fine, close, over }

/// Close from 80 percent of a monthly budget, over once it is passed.
BudgetLevel budgetLevel(int spentCents, int? budgetCents) {
  if (budgetCents == null || budgetCents <= 0) return BudgetLevel.none;
  if (spentCents > budgetCents) return BudgetLevel.over;
  return spentCents >= budgetCents * 0.8 ? BudgetLevel.close : BudgetLevel.fine;
}
