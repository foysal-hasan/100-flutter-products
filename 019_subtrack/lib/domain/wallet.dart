import 'package:subtrack/core/core.dart';

import 'money.dart';
import 'subscription.dart';

/// Card or account that subscriptions are charged to.
class PaymentCard extends Entity {
  const PaymentCard({
    required this.id,
    required this.label,
    required this.lastDigits,
    required this.expires,
    required this.color,
  });

  @override
  final String id;
  final String label;
  final String lastDigits;

  /// Any day in the last valid month.
  final DateTime expires;
  final int color;

  /// First day on which the card no longer works.
  DateTime get invalidFrom => DateTime(expires.year, expires.month + 1);

  bool worksOn(DateTime date) => date.dateOnly.isBefore(invalidFrom);

  @override
  List<Object?> get props => [id, label, lastDigits, expires, color];
}

/// Someone who shares subscriptions with the user.
class Person extends Entity {
  const Person({required this.id, required this.name});

  @override
  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Money received from a person.
class Settlement extends Entity {
  const Settlement({
    required this.id,
    required this.personId,
    required this.amount,
    required this.date,
  });

  @override
  final String id;
  final String personId;
  final double amount;
  final DateTime date;

  @override
  List<Object?> get props => [id, personId, amount, date];
}

/// What one person owes for charges of the month containing [now].
class PersonBalance {
  PersonBalance(
    this.person,
    List<Subscription> all,
    List<Settlement> settlements,
    DateTime now,
  ) : shared = all.where((s) => s.sharedWith.contains(person.id)).toList(),
      settlements = settlements.where((s) => s.personId == person.id).toList()
        ..sort((a, b) => b.date.compareTo(a.date)),
      _month = monthOf(now);

  final Person person;
  final List<Subscription> shared;
  final List<Settlement> settlements;
  final DateTime _month;

  double get due => sumMoney(
    shared.expand(
      (s) => s
          .chargesBetween(_month, DateTime(_month.year, _month.month + 1, 0))
          .map((d) => s.shareOf(s.priceOn(d))),
    ),
  );

  double get received => sumMoney(
    settlements.where((s) => monthOf(s.date) == _month).map((s) => s.amount),
  );

  double get open {
    final rest = roundCents(due - received);
    return rest < 0 ? 0 : rest;
  }
}

enum Usage {
  often('Often'),
  sometimes('Sometimes'),
  rarely('Hardly ever');

  const Usage(this.label);

  final String label;
}

/// Answer to "how much do you use this?".
class UsageCheck extends Entity {
  const UsageCheck({
    required this.id,
    required this.subscriptionId,
    required this.usage,
    required this.date,
  });

  @override
  final String id;
  final String subscriptionId;
  final Usage usage;
  final DateTime date;

  @override
  List<Object?> get props => [id, subscriptionId, usage, date];
}

UsageCheck? lastCheck(String subscriptionId, List<UsageCheck> checks) {
  UsageCheck? latest;
  for (final check in checks.where((c) => c.subscriptionId == subscriptionId)) {
    if (latest == null || check.date.isAfter(latest.date)) latest = check;
  }
  return latest;
}

/// Active subscriptions not rated within [days], most expensive first.
List<Subscription> needsReview(
  List<Subscription> subscriptions,
  List<UsageCheck> checks,
  DateTime now, {
  int days = 60,
}) => subscriptions.where((s) {
  if (!s.isActive || s.inTrial(now)) return false;
  final last = lastCheck(s.id, checks);
  return last == null || daysBetween(last.date, now) >= days;
}).toList()..sort((a, b) => b.yearlyCost.compareTo(a.yearlyCost));

/// Active subscriptions last rated as hardly used.
List<Subscription> unused(
  List<Subscription> subscriptions,
  List<UsageCheck> checks,
) => subscriptions
    .where((s) => s.isActive && lastCheck(s.id, checks)?.usage == Usage.rarely)
    .toList();
