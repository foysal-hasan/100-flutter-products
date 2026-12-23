import 'package:solemate/core/core.dart';

import 'bookmark.dart';
import 'drop.dart';
import 'order.dart';
import 'shoe_size.dart';
import 'size_alert.dart';
import 'sneaker.dart';

enum NoticeKind {
  drop('Drops'),
  size('Sizes'),
  price('Prices'),
  order('Orders');

  const NoticeKind(this.label);

  final String label;
}

/// One inbox message. [targetId] is a drop, sneaker or order id by [kind].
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

/// Derives the inbox from what happened to the shopper's data, newest first.
List<Notice> buildInbox({
  required DateTime now,
  required List<Sneaker> sneakers,
  required List<Drop> drops,
  required List<DropEntry> entries,
  required List<DropReminder> reminders,
  required List<SizeAlert> alerts,
  required List<SavedItem> saved,
  required List<Order> orders,
  SizeSystem sizes = SizeSystem.eu,
  Set<NoticeKind> muted = const {},
}) {
  final shoeById = {for (final shoe in sneakers) shoe.id: shoe};
  final dropById = {for (final drop in drops) drop.id: drop};
  final notices = <Notice>[];
  void add(
    NoticeKind kind,
    String id,
    String title,
    String body,
    DateTime at,
    String target,
  ) {
    if (muted.contains(kind) || at.isAfter(now)) return;
    notices.add(
      Notice(
        id: id,
        kind: kind,
        title: title,
        body: body,
        at: at,
        targetId: target,
      ),
    );
  }

  for (final entry in entries) {
    final drop = dropById[entry.id];
    final shoe = shoeById[drop?.sneakerId];
    if (drop == null || shoe == null) continue;
    final size = sizes.format(entry.size);
    switch (entry.statusAt(drop, now)) {
      case EntryStatus.won:
        add(
          .drop,
          'won-${drop.id}',
          'You won ${shoe.name}',
          '$size is reserved for you for 24 hours.',
          drop.resultsAt,
          drop.id,
        );
      case EntryStatus.missed:
        add(
          .drop,
          'missed-${drop.id}',
          '${shoe.name}: not this time',
          'Your ticket was not drawn. See what is dropping next.',
          drop.resultsAt,
          drop.id,
        );
      case EntryStatus.expired:
        add(
          .drop,
          'expired-${drop.id}',
          '${shoe.name} reservation expired',
          'The 24 hour window to buy has passed.',
          entry.buyBefore(drop),
          drop.id,
        );
      case EntryStatus.pending || EntryStatus.purchased:
        break;
    }
  }
  for (final reminder in reminders) {
    final drop = dropById[reminder.id];
    final shoe = shoeById[drop?.sneakerId];
    if (drop == null || shoe == null) continue;
    add(
      .drop,
      'open-${drop.id}',
      '${shoe.name} is live',
      drop.kind == DropKind.draw
          ? 'The draw is open. Pick your size to enter.'
          : '${drop.pairs} pairs, one per person.',
      drop.opensAt,
      drop.id,
    );
  }
  for (final alert in alerts) {
    final shoe = shoeById[alert.sneakerId];
    if (shoe == null || !alert.isReady(shoe, now)) continue;
    add(
      .size,
      'size-${alert.id}',
      '${shoe.name} is back in your size',
      '${sizes.format(alert.size)}, '
          '${shoe.availableAt(alert.size, now)} left.',
      alert.restockedAt(shoe, now) ?? alert.createdAt,
      shoe.id,
    );
  }
  for (final item in saved) {
    final shoe = shoeById[item.id];
    final before = item.priceWhenSaved;
    if (shoe == null || before == null || shoe.price >= before) continue;
    add(
      .price,
      'price-${shoe.id}-${shoe.price}',
      '${shoe.name} is reduced',
      'Now ${Fmt.money(shoe.price, decimals: 0)}, was '
          '${Fmt.money(before, decimals: 0)} when you saved it.',
      shoe.reducedAt ?? now,
      shoe.id,
    );
  }
  for (final order in orders) {
    if (order.cancelledAt != null) {
      add(
        .order,
        'cancel-${order.id}',
        'Order ${order.id} cancelled',
        '${Fmt.money(order.total)} goes back to you.',
        order.cancelledAt!,
        order.id,
      );
      continue;
    }
    final stage = order.stageAt(now);
    add(
      .order,
      '${stage.name}-${order.id}',
      stage.label,
      '${order.id}. ${stage.detail}.',
      order.reachedAt(stage),
      order.id,
    );
  }
  return notices..sort((a, b) => b.at.compareTo(a.at));
}
