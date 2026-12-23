import 'dart:math' as math;

import 'package:budgetbee/core/core.dart';

import 'envelope.dart';
import 'money.dart';
import 'spend.dart';

enum EnvelopeHealth { empty, healthy, low, overspent }

/// One envelope in one month.
class EnvelopeStatus extends Equatable {
  const EnvelopeStatus({
    required this.envelope,
    this.carried = 0,
    this.assigned = 0,
    this.spent = 0,
  });

  final Envelope envelope;
  final double carried;

  /// Assigned this month, including money moved in and out.
  final double assigned;
  final double spent;

  double get funded => roundCents(carried + assigned);

  double get available => roundCents(funded - spent);

  double get usedRatio {
    if (funded > 0) return spent / funded;
    return spent > 0 ? 1 : 0;
  }

  EnvelopeHealth health({double lowAt = 0.8}) {
    if (available < 0) return EnvelopeHealth.overspent;
    if (funded <= 0) return EnvelopeHealth.empty;
    // Spending a savings balance is the point; only spending triggers "low".
    return spent > 0 && usedRatio >= lowAt
        ? EnvelopeHealth.low
        : EnvelopeHealth.healthy;
  }

  /// What can be spent per remaining day of the month, today included.
  double perDay(DateTime now) => available <= 0
      ? 0
      : roundCents(available / (daysInMonth(now) - now.day + 1));

  @override
  List<Object?> get props => [envelope, carried, assigned, spent];
}

/// The whole budget in one month.
class MonthBudget {
  const MonthBudget({
    required this.month,
    required this.statuses,
    required this.income,
    required this.readyToAssign,
  });

  final DateTime month;
  final List<EnvelopeStatus> statuses;
  final double income;

  /// Money received but not yet in an envelope. Negative when too much was
  /// assigned.
  final double readyToAssign;

  List<EnvelopeStatus> get active =>
      statuses.where((s) => !s.envelope.archived).toList();

  double get assigned => sumMoney(statuses.map((s) => s.assigned));
  double get spent => sumMoney(statuses.map((s) => s.spent));
  double get available => sumMoney(statuses.map((s) => s.available));

  EnvelopeStatus? of(String envelopeId) =>
      statuses.where((s) => s.envelope.id == envelopeId).firstOrNull;
}

/// Derives every balance from the recorded events, so nothing can go stale.
///
/// Unspent money rolls over when the envelope allows it; otherwise it returns
/// to the pool. Overspending is taken from the pool when the month closes.
class BudgetBook {
  BudgetBook({
    required this.envelopes,
    this.spends = const [],
    this.assignments = const [],
    this.moves = const [],
    this.incomes = const [],
  });

  final List<Envelope> envelopes;
  final List<Spend> spends;
  final List<Assignment> assignments;
  final List<Move> moves;
  final List<Income> incomes;

  final Map<DateTime, MonthBudget> _cache = {};

  late final DateTime? firstMonth =
      [
        ...spends.map((s) => s.date),
        ...assignments.map((a) => a.month),
        ...moves.map((m) => m.date),
        ...incomes.map((i) => i.date),
      ].fold<DateTime?>(null, (first, d) {
        final month = monthOf(d);
        return first == null || month.isBefore(first) ? month : first;
      });

  MonthBudget month(DateTime date) {
    final month = monthOf(date);
    final cached = _cache[month];
    if (cached != null) return cached;
    final first = firstMonth;
    final previous = first == null || !month.isAfter(first)
        ? null
        : this.month(addMonths(month, -1));
    final monthSpends = spends.where((s) => monthOf(s.date) == month).toList();
    final statuses = [
      for (final envelope in envelopes)
        EnvelopeStatus(
          envelope: envelope,
          carried: envelope.rollover
              ? math.max(0, previous?.of(envelope.id)?.available ?? 0)
              : 0,
          assigned: roundCents(
            baseAssigned(envelope.id, month) + netMoves(envelope.id, month),
          ),
          spent: sumMoney(monthSpends.map((s) => s.amountFrom(envelope.id))),
        ),
    ];
    bool upTo(DateTime d) => !monthOf(d).isAfter(month);
    final cash =
        sumMoney(incomes.where((i) => upTo(i.date)).map((i) => i.amount)) -
        sumMoney(spends.where((s) => upTo(s.date)).map((s) => s.amount));
    return _cache[month] = MonthBudget(
      month: month,
      statuses: statuses,
      income: sumMoney(
        incomes.where((i) => monthOf(i.date) == month).map((i) => i.amount),
      ),
      readyToAssign: roundCents(
        cash - sumMoney(statuses.map((s) => s.available)),
      ),
    );
  }

  double baseAssigned(String envelopeId, DateTime month) =>
      assignments
          .where((a) => a.id == Assignment.idFor(envelopeId, month))
          .firstOrNull
          ?.amount ??
      0;

  double netMoves(String envelopeId, DateTime month) => sumMoney(
    moves
        .where((m) => monthOf(m.date) == monthOf(month))
        .expand(
          (m) => [
            if (m.toId == envelopeId) m.amount,
            if (m.fromId == envelopeId) -m.amount,
          ],
        ),
  );

  /// An envelope with history is archived rather than deleted.
  bool canDelete(String envelopeId) =>
      !spends.any((s) => s.splits.any((p) => p.envelopeId == envelopeId)) &&
      !moves.any((m) => m.fromId == envelopeId || m.toId == envelopeId) &&
      !assignments.any((a) => a.envelopeId == envelopeId && a.amount != 0);
}

/// Explains why money cannot be moved, or null when it can.
String? validateMove(EnvelopeStatus from, String toId, double amount) {
  if (from.envelope.id == toId) return 'Choose a different envelope';
  if (amount <= 0) return 'Enter an amount above zero';
  if (amount > from.available) {
    return 'Only ${from.available.toStringAsFixed(2)} is available';
  }
  return null;
}

/// The everyday envelope with the most to spare for covering [envelopeId].
/// Savings are only suggested when nothing else has money.
EnvelopeStatus? suggestDonor(MonthBudget budget, String envelopeId) {
  final donors =
      budget.active
          .where((s) => s.envelope.id != envelopeId && s.available > 0)
          .toList()
        ..sort((a, b) {
          final savings = [a, b]
              .map((s) => s.envelope.group == EnvelopeGroup.savings ? 1 : 0)
              .toList();
          return savings[0] != savings[1]
              ? savings[0].compareTo(savings[1])
              : b.available.compareTo(a.available);
        });
  return donors.firstOrNull;
}

enum AssignStrategy {
  plan('Monthly plan'),
  lastMonth('Spent last month'),
  average('3-month average');

  const AssignStrategy(this.label);

  final String label;
}

/// Suggested assignment per envelope id for [month]. Essentials are funded
/// first; nothing is ever taken away or drawn beyond the money available.
Map<String, double> suggestAssignments(
  BudgetBook book,
  DateTime month,
  AssignStrategy strategy,
) {
  final budget = book.month(month);
  var pool = math.max(0.0, budget.readyToAssign);
  double spentIn(String id, int monthsAgo) =>
      book.month(addMonths(month, -monthsAgo)).of(id)?.spent ?? 0;
  final result = <String, double>{};
  final ordered = [...budget.active]
    ..sort((a, b) => a.envelope.group.index.compareTo(b.envelope.group.index));
  for (final status in ordered) {
    final id = status.envelope.id;
    final target = switch (strategy) {
      AssignStrategy.plan => status.envelope.limit,
      AssignStrategy.lastMonth => spentIn(id, 1),
      AssignStrategy.average =>
        (spentIn(id, 1) + spentIn(id, 2) + spentIn(id, 3)) / 3,
    };
    final add = math.min(pool, math.max(0.0, target - status.assigned));
    pool -= add;
    result[id] = roundCents(status.assigned + add);
  }
  return result;
}
