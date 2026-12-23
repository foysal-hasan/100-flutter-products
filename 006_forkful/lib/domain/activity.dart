import 'package:forkful/core/core.dart' show Equatable;

import 'food_order.dart';
import 'review.dart';
import 'voucher.dart';

enum ActivityKind { live, delivered, rate, refund, voucher }

/// An inbox entry computed from orders, vouchers and reviews.
class Activity extends Equatable {
  const Activity({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    this.orderId,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String? orderId;

  static const _freshFor = Duration(days: 7);

  /// Older entries count as read so the badge only reports recent news.
  bool isUnread(Set<String> read, DateTime now) =>
      !read.contains(id) && now.difference(at) < _freshFor;

  @override
  List<Object?> get props => [id, kind, title, body, at, orderId];
}

const _rateWindow = Duration(days: 14);
const _expiryNotice = Duration(days: 5);

List<Activity> buildActivity({
  required List<FoodOrder> orders,
  required List<Voucher> vouchers,
  required List<Review> reviews,
  required DateTime now,
}) {
  final reviewed = {for (final r in reviews) r.orderId};
  return [
    for (final o in orders)
      ...switch (o.stageAt(now)) {
        OrderStage.cancelled => [
          Activity(
            id: 'cancel-${o.id}',
            kind: ActivityKind.refund,
            title: 'Order ${o.number} cancelled',
            body: '${o.restaurantName} was refunded to ${o.payment}.',
            at: o.cancelledAt!,
            orderId: o.id,
          ),
        ],
        OrderStage.delivered => [
          if (o.refunded > 0)
            Activity(
              id: 'refund-${o.id}',
              kind: ActivityKind.refund,
              title: 'Refund issued',
              body:
                  '\$${(o.refunded / 100).toStringAsFixed(2)} for order '
                  '${o.number}.',
              at: o.deliveredAt.add(const Duration(hours: 1)),
              orderId: o.id,
            ),
          !reviewed.contains(o.id) &&
                  now.difference(o.deliveredAt) <= _rateWindow
              ? Activity(
                  id: 'rate-${o.id}',
                  kind: ActivityKind.rate,
                  title: 'How was ${o.restaurantName}?',
                  body: 'Rate your order to help other people choose.',
                  at: o.deliveredAt,
                  orderId: o.id,
                )
              : Activity(
                  id: 'done-${o.id}',
                  kind: ActivityKind.delivered,
                  title:
                      '${o.restaurantName} ${o.pickup ? 'collected' : 'delivered'}',
                  body: '${o.itemCount} items, order ${o.number}.',
                  at: o.deliveredAt,
                  orderId: o.id,
                ),
        ],
        final stage => [
          Activity(
            id: '${stage.name}-${o.id}',
            kind: ActivityKind.live,
            title: '${o.restaurantName}: ${o.labelFor(stage).toLowerCase()}',
            body: '${o.detailFor(stage)}.',
            at: now,
            orderId: o.id,
          ),
        ],
      },
    for (final v in vouchers)
      if (v.isActive(now) && v.expiresAt.difference(now) <= _expiryNotice)
        Activity(
          id: 'voucher-${v.id}',
          kind: ActivityKind.voucher,
          title: '${v.code} expires soon',
          body: '${v.title}. Use it before it is gone.',
          at: v.expiresAt.subtract(_expiryNotice),
        ),
  ]..sort((a, b) => b.at.compareTo(a.at));
}
