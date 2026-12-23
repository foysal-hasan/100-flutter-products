import 'package:gadgetry/core/core.dart';

import 'claim.dart';
import 'device.dart';
import 'gadget.dart';
import 'order.dart';
import 'trade_in.dart';

enum NoticeKind {
  price('Prices'),
  order('Orders'),
  repair('Repairs'),
  cover('Cover'),
  tradeIn('Trade-in');

  const NoticeKind(this.label);

  final String label;
}

/// One inbox message. [targetId] is a gadget, order, claim or device by
/// [kind]; trade-ins have a single page.
class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.at,
    required this.targetId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final DateTime at;
  final String targetId;

  @override
  List<Object?> get props => [id, kind, title, body, at, targetId];
}

/// Warranties are announced this long before they end.
const coverReminder = Duration(days: 45);

/// Derives the inbox from prices, orders, repairs and devices, newest first.
List<Notice> buildInbox({
  required DateTime now,
  required List<Gadget> gadgets,
  required List<PriceAlert> alerts,
  required List<Order> orders,
  required List<Claim> claims,
  required List<Device> devices,
  required List<TradeIn> tradeIns,
  Set<NoticeKind> muted = const {},
}) {
  final byId = {for (final gadget in gadgets) gadget.id: gadget};
  final notices = <Notice>[];
  void add(
    NoticeKind kind,
    String key,
    String title,
    String body,
    DateTime at,
    String target,
  ) {
    if (muted.contains(kind) || at.isAfter(now)) return;
    notices.add(
      Notice(
        id: '$key-$target',
        kind: kind,
        title: title,
        body: body,
        at: at,
        targetId: target,
      ),
    );
  }

  for (final alert in alerts) {
    final gadget = byId[alert.id];
    if (gadget == null || !alert.isReached(gadget)) continue;
    final since = gadget.prices.last.since;
    add(
      .price,
      'alert-${gadget.price}',
      '${gadget.name} reached your price',
      'Now ${Fmt.money(gadget.price, decimals: 0)}, you asked for '
          '${Fmt.money(alert.target, decimals: 0)}.',
      since.isBefore(alert.createdAt) ? alert.createdAt : since,
      gadget.id,
    );
  }
  for (final order in orders) {
    if (order.isCancelled) {
      add(
        .order,
        'cancelled',
        'Order cancelled',
        '${order.id}. Nothing was charged.',
        order.cancelledAt!,
        order.id,
      );
      continue;
    }
    final stage = order.stageAt(now);
    add(
      .order,
      stage.name,
      stage.label,
      '${order.lines.map((l) => l.name).join(', ')}.',
      order.reachedAt(stage),
      order.id,
    );
    for (final line in order.lines) {
      final gadget = byId[line.gadgetId];
      final amount = order.priceMatchFor(line, gadget, now);
      if (gadget == null || amount == null) continue;
      add(
        .order,
        'match-${line.id}',
        '${Fmt.money(amount)} back for you',
        '${line.name} got cheaper after you bought it. Claim the '
            'difference.',
        gadget.prices.last.since,
        order.id,
      );
    }
  }
  for (final claim in claims) {
    if (claim.isWithdrawn) continue;
    final stage = claim.stageAt(now);
    add(
      .repair,
      stage.name,
      stage.label,
      claim.deviceName,
      claim.reachedAt(stage),
      claim.id,
    );
  }
  for (final device in devices) {
    if (!device.isCoveredAt(now)) continue;
    add(
      .cover,
      'cover',
      '${device.name}: cover ends soon',
      'Until ${Fmt.date(device.coveredUntil)}. Report defects before then.',
      device.coveredUntil.subtract(coverReminder),
      device.id,
    );
  }
  for (final offer in tradeIns) {
    if (offer.statusAt(now) != TradeInStatus.ready) continue;
    add(
      .tradeIn,
      'offer',
      'Trade-in offer ends '
          '${Fmt.weekday(offer.validUntil)}',
      '${Fmt.money(offer.value, decimals: 0)} for your ${offer.name}.',
      offer.validUntil.subtract(const Duration(days: 4)),
      offer.id,
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
