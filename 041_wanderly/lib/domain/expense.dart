import 'package:wanderly/core/core.dart';

import 'trip.dart';

/// Money spent on a trip, or a repayment between two travellers.
class Expense extends Entity {
  const Expense({
    required this.id,
    required this.tripId,
    required this.title,
    required this.category,
    required this.cents,
    required this.currency,
    required this.date,
    required this.paidBy,
    required this.sharedBy,
    this.rate = 1,
    this.isRepayment = false,
  });

  @override
  final String id;
  final String tripId;
  final String title;
  final ActivityKind category;

  /// Hundredths of [currency].
  final int cents;
  final String currency;

  /// Trip-currency units per unit of [currency].
  final double rate;
  final DateTime date;
  final String paidBy;
  final List<String> sharedBy;

  /// Repayments settle debts and never count as spending.
  final bool isRepayment;

  int get tripCents => (cents * rate).round();

  /// Equal split in cents. The first travellers absorb the remainder so the
  /// shares always add up to [tripCents].
  Map<String, int> get shares {
    if (sharedBy.isEmpty) return const {};
    final base = tripCents ~/ sharedBy.length;
    final extra = tripCents - base * sharedBy.length;
    return {
      for (final (i, id) in sharedBy.indexed) id: base + (i < extra ? 1 : 0),
    };
  }

  @override
  List<Object?> get props => [
    id,
    tripId,
    title,
    category,
    cents,
    currency,
    rate,
    date,
    paidBy,
    sharedBy,
    isRepayment,
  ];
}

/// One suggested repayment.
class Settlement extends Equatable {
  const Settlement({required this.from, required this.to, required this.cents});

  final String from;
  final String to;
  final int cents;

  @override
  List<Object?> get props => [from, to, cents];
}

/// Totals and balances over the expenses of a single trip.
class Ledger {
  const Ledger(this.trip, this.expenses);

  factory Ledger.of(Trip trip, List<Expense> all) =>
      Ledger(trip, all.where((e) => e.tripId == trip.id).toList());

  final Trip trip;
  final List<Expense> expenses;

  Iterable<Expense> get spending => expenses.where((e) => !e.isRepayment);

  int get totalCents => spending.fold(0, (sum, e) => sum + e.tripCents);
  int get budgetCents => (trip.budget * 100).round();
  int get leftCents => budgetCents - totalCents;
  double get used => budgetCents <= 0 ? 0 : totalCents / budgetCents;

  int categoryCents(ActivityKind kind) => spending
      .where((e) => e.category == kind)
      .fold(0, (sum, e) => sum + e.tripCents);

  int dayCents(DateTime date) => spending
      .where((e) => e.date.isSameDay(date))
      .fold(0, (sum, e) => sum + e.tripCents);

  /// What can still be spent per day. Counts all days before departure and the
  /// remaining ones, today included, during the trip; null once it is over.
  int? allowanceCents(DateTime now) {
    final daysLeft = switch (trip.phase(now)) {
      TripPhase.past => 0,
      TripPhase.current => trip.days - trip.dayOf(now)!,
      TripPhase.upcoming => trip.days,
    };
    if (daysLeft == 0) return null;
    return leftCents <= 0 ? 0 : leftCents ~/ daysLeft;
  }

  /// Positive: is owed money. Negative: owes money. Always sums to zero.
  Map<String, int> get balances {
    final result = {for (final id in trip.travellerIds) id: 0};
    for (final e in expenses.where((e) => e.sharedBy.isNotEmpty)) {
      result[e.paidBy] = (result[e.paidBy] ?? 0) + e.tripCents;
      for (final MapEntry(:key, :value) in e.shares.entries) {
        result[key] = (result[key] ?? 0) - value;
      }
    }
    return result;
  }

  /// Few repayments that clear every balance: the largest debtor pays the
  /// largest creditor until nothing is left.
  List<Settlement> get settlements {
    final open = balances;
    final result = <Settlement>[];
    while (true) {
      final sorted = open.entries.toList()
        ..sort((a, b) => a.value.compareTo(b.value));
      if (sorted.isEmpty || sorted.first.value >= 0) return result;
      final debtor = sorted.first;
      final creditor = sorted.last;
      final cents = -debtor.value < creditor.value
          ? -debtor.value
          : creditor.value;
      open[debtor.key] = debtor.value + cents;
      open[creditor.key] = creditor.value - cents;
      result.add(Settlement(from: debtor.key, to: creditor.key, cents: cents));
    }
  }

  /// Whether [travellerId] appears in any expense and so cannot be removed.
  bool involves(String travellerId) => expenses.any(
    (e) => e.paidBy == travellerId || e.sharedBy.contains(travellerId),
  );

  /// Spreadsheet export; quotes in titles are escaped.
  String toCsv() => [
    'Date,Title,Category,Amount,Currency,Amount (${trip.currency})',
    for (final e in spending)
      [
        e.date.toIso8601String().substring(0, 10),
        '"${e.title.replaceAll('"', '""')}"',
        e.category.name,
        (e.cents / 100).toStringAsFixed(2),
        e.currency,
        (e.tripCents / 100).toStringAsFixed(2),
      ].join(','),
  ].join('\n');
}

enum ExpenseSort { newest, largest }

List<Expense> filterExpenses(
  Iterable<Expense> all, {
  String query = '',
  ActivityKind? category,
  ExpenseSort sort = ExpenseSort.newest,
}) =>
    all
        .where(
          (e) =>
              (category == null || e.category == category) &&
              e.title.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList()
      ..sort(
        (a, b) => sort == ExpenseSort.newest
            ? b.date.compareTo(a.date)
            : b.tripCents.compareTo(a.tripCents),
      );
