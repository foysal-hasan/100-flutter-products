import 'package:stockroom/core/core.dart';

import 'access.dart';
import 'product.dart';
import 'purchase_order.dart';
import 'stock_count.dart';

enum NoticeKind { outOfStock, lowStock, lateOrder, countReview }

/// Alert derived from live data. The id changes when the problem recurs, so an
/// old read mark never hides a new alert.
class Notice extends Equatable {
  const Notice(this.id, this.kind, this.title, this.detail, this.targetId);

  final String id;
  final NoticeKind kind;
  final String title;
  final String detail;

  /// Product, order or count to open.
  final String targetId;

  @override
  List<Object?> get props => [id];
}

List<Notice> notices({
  required Iterable<Product> products,
  required Iterable<PurchaseOrder> orders,
  required Iterable<StockCount> counts,
  required Role role,
  required DateTime now,
}) => [
  for (final o in orders)
    if (o.isLate(now))
      Notice(
        'late-${o.id}-${o.expected.toIso8601String()}',
        NoticeKind.lateOrder,
        '${o.number} is late',
        'Expected ${Fmt.dayMonth(o.expected)}, ${o.orderedUnits - o.receivedUnits} units outstanding',
        o.id,
      ),
  if (role.canManage)
    for (final c in counts)
      if (c.status == CountStatus.review)
        Notice(
          'count-${c.id}',
          NoticeKind.countReview,
          '${c.number} waits for review',
          '${c.differences.length} differences counted by ${c.countedBy}',
          c.id,
        ),
  for (final p in lowStock(products))
    if (p.isOut)
      Notice(
        'out-${p.id}',
        NoticeKind.outOfStock,
        '${p.name} is out of stock',
        '${p.sku} · bin ${p.bin}',
        p.id,
      )
    else
      Notice(
        'low-${p.id}-${p.quantity}',
        NoticeKind.lowStock,
        '${p.name} is low',
        '${p.quantity} left, reorder at ${p.reorderLevel}',
        p.id,
      ),
];
