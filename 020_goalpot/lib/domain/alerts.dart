import 'package:goalpot/core/core.dart';

import 'goal.dart';
import 'money.dart';

enum AlertKind { full, behind, deadline, milestone, autosaved }

/// News about a pot, computed from its entries.
class PotAlert extends Equatable {
  const PotAlert({
    required this.id,
    required this.kind,
    required this.goal,
    required this.date,
    this.amount = 0,
    this.percent = 0,
  });

  /// Changes with the event, so new events show even after a dismissal.
  final String id;
  final AlertKind kind;
  final Goal goal;
  final DateTime date;
  final double amount;
  final int percent;

  @override
  List<Object?> get props => [id, kind, goal, date, amount, percent];
}

List<PotAlert> potAlerts(
  List<GoalProgress> pots,
  DateTime now, {
  bool warnWhenBehind = true,
}) {
  final alerts = <PotAlert>[];
  for (final pot in pots.where((p) => p.goal.isActive)) {
    final goal = pot.goal;
    if (pot.isComplete) {
      alerts.add(
        PotAlert(
          id: 'full-${goal.id}-${goal.target}',
          kind: AlertKind.full,
          goal: goal,
          date: pot.milestones[100] ?? now,
          amount: pot.saved,
        ),
      );
      continue;
    }
    if (pot.daysLeft <= 30) {
      alerts.add(
        PotAlert(
          id: 'deadline-${goal.id}-${goal.deadline.toIso8601String()}',
          kind: AlertKind.deadline,
          goal: goal,
          date: goal.deadline,
          amount: pot.remaining,
        ),
      );
    } else if (warnWhenBehind && !pot.isOnTrack) {
      alerts.add(
        PotAlert(
          id: 'behind-${goal.id}-${now.year}-${now.month}',
          kind: AlertKind.behind,
          goal: goal,
          date: now,
          amount: pot.neededPerMonth,
        ),
      );
    }
    for (final MapEntry(:key, :value) in pot.milestones.entries) {
      if (daysBetween(value, now) <= 14) {
        alerts.add(
          PotAlert(
            id: 'mile-${goal.id}-$key',
            kind: AlertKind.milestone,
            goal: goal,
            date: value,
            percent: key,
          ),
        );
      }
    }
    for (final e in pot.entries) {
      if (e.source == EntrySource.auto && daysBetween(e.date, now) <= 7) {
        alerts.add(
          PotAlert(
            id: 'auto-${e.id}',
            kind: AlertKind.autosaved,
            goal: goal,
            date: e.date,
            amount: e.amount,
          ),
        );
      }
    }
  }
  return alerts..sort((a, b) {
    final kind = a.kind.index.compareTo(b.kind.index);
    return kind != 0 ? kind : b.date.compareTo(a.date);
  });
}
