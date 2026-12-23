import 'package:subtrack/core/core.dart';

import 'money.dart';
import 'spending.dart';
import 'subscription.dart';
import 'wallet.dart';

enum AlertKind {
  trialEnds,
  cardFails,
  overLimit,
  cancelSoon,
  renewal,
  priceRise,
}

class SubAlert extends Equatable {
  const SubAlert({
    required this.id,
    required this.kind,
    this.subscription,
    this.card,
    this.date,
    this.amount = 0,
  });

  /// Changes with the event, so a dismissed alert can return next time.
  final String id;
  final AlertKind kind;
  final Subscription? subscription;
  final PaymentCard? card;
  final DateTime? date;
  final double amount;

  @override
  List<Object?> get props => [id, kind, subscription, card, date, amount];
}

/// Everything worth knowing today, most urgent kind first.
List<SubAlert> subscriptionAlerts(
  List<Subscription> subscriptions,
  List<PaymentCard> cards,
  DateTime now, {
  int remindDays = 3,
  double monthlyLimit = 0,
}) {
  String day(DateTime d) => '${d.year}-${d.month}-${d.day}';
  final alerts = <SubAlert>[];
  for (final s in subscriptions) {
    final next = s.nextCharge(now);
    if (next == null) continue;
    final days = daysBetween(now, next);
    if (s.inTrial(now)) {
      if (days <= 7) {
        alerts.add(
          SubAlert(
            id: 'trial-${s.id}-${day(next)}',
            kind: AlertKind.trialEnds,
            subscription: s,
            date: next,
            amount: s.priceOn(next),
          ),
        );
      }
      continue;
    }
    final by = s.noticeDays > 0 && s.isActive ? s.cancelBy(now) : null;
    final left = by == null ? -1 : daysBetween(now, by);
    if (left >= 0 && left <= 7) {
      alerts.add(
        SubAlert(
          id: 'notice-${s.id}-${day(by!)}',
          kind: AlertKind.cancelSoon,
          subscription: s,
          date: by,
          amount: s.priceOn(next),
        ),
      );
    }
    if (days <= remindDays) {
      alerts.add(
        SubAlert(
          id: 'renew-${s.id}-${day(next)}',
          kind: AlertKind.renewal,
          subscription: s,
          date: next,
          amount: s.priceOn(next),
        ),
      );
    }
    for (final change in s.priceChanges) {
      final since = daysBetween(change.from, now);
      final before = s.priceOn(
        DateTime(change.from.year, change.from.month, change.from.day - 1),
      );
      if (since.abs() <= 30 && change.price > before) {
        alerts.add(
          SubAlert(
            id: 'price-${s.id}-${day(change.from)}',
            kind: AlertKind.priceRise,
            subscription: s,
            date: change.from,
            amount: roundCents(change.price - before),
          ),
        );
      }
    }
  }
  for (final card in cards) {
    final affected = subscriptions
        .where((s) => s.cardId == card.id && s.isActive)
        .where((s) => !card.worksOn(s.nextCharge(now) ?? now))
        .length;
    if (affected > 0) {
      alerts.add(
        SubAlert(
          id: 'card-${card.id}-${day(card.invalidFrom)}',
          kind: AlertKind.cardFails,
          card: card,
          date: card.invalidFrom,
          amount: affected.toDouble(),
        ),
      );
    }
  }
  final total = ownMonthlyTotal(subscriptions);
  if (monthlyLimit > 0 && total > monthlyLimit) {
    alerts.add(
      SubAlert(
        id: 'limit-${now.year}-${now.month}-$total',
        kind: AlertKind.overLimit,
        amount: roundCents(total - monthlyLimit),
      ),
    );
  }
  final far = DateTime(9999);
  return alerts..sort((a, b) {
    final kind = a.kind.index.compareTo(b.kind.index);
    return kind != 0 ? kind : (a.date ?? far).compareTo(b.date ?? far);
  });
}
