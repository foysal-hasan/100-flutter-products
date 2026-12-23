import 'package:equatable/equatable.dart';

import 'order.dart';
import 'portfolio.dart';
import 'watchlist.dart';

enum ActivityKind { bought, sold, orderClosed, alert, dividend }

/// One line of the activity feed.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.date,
    required this.symbol,
    required this.amount,
    this.shares = 0,
    this.orderId,
  });

  final String id;
  final ActivityKind kind;
  final DateTime date;
  final String symbol;

  /// Cash amount, or the target price of an alert.
  final double amount;
  final int shares;
  final String? orderId;

  @override
  List<Object?> get props => [id, kind, date, symbol, amount, shares, orderId];
}

/// Fills, closed orders, alerts and dividends, newest first.
List<Activity> buildActivity({
  required Iterable<Order> orders,
  required Iterable<PriceAlert> alerts,
  required Portfolio portfolio,
}) => [
  for (final o in orders)
    if (!o.isOpen)
      Activity(
        id: 'order-${o.id}',
        kind: !o.isFilled
            ? ActivityKind.orderClosed
            : o.isBuy
            ? ActivityKind.bought
            : ActivityKind.sold,
        date: o.closedAt ?? o.placedAt,
        symbol: o.symbol,
        amount: o.total,
        shares: o.shares,
        orderId: o.id,
      ),
  for (final a in alerts)
    if (!a.isActive)
      Activity(
        id: 'alert-${a.id}',
        kind: ActivityKind.alert,
        date: a.triggeredAt!,
        symbol: a.symbol,
        amount: a.price,
      ),
  for (final d in portfolio.dividends)
    Activity(
      id: 'dividend-${d.symbol}-${d.date.toIso8601String()}',
      kind: ActivityKind.dividend,
      date: d.date,
      symbol: d.symbol,
      amount: d.total,
      shares: d.shares,
    ),
]..sort((a, b) => b.date.compareTo(a.date));
