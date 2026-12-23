import 'movement.dart';
import 'product.dart';
import 'purchase_order.dart';

/// Average units leaving per day over the last [days] days, counting sales and
/// job use but not losses, damage or corrections.
double dailyUsage(
  String productId,
  Iterable<Movement> movements,
  DateTime now, {
  int days = 30,
}) {
  final from = now.subtract(Duration(days: days));
  final units = movements
      .where(
        (m) =>
            m.productId == productId &&
            m.type == MovementType.stockOut &&
            (m.reason == 'Sale' || m.reason == 'Used on job') &&
            m.date.isAfter(from) &&
            !m.date.isAfter(now),
      )
      .fold<int>(0, (sum, m) => sum + m.quantity);
  return units / days;
}

/// Days until stock runs out at the current pace, or null without usage.
int? daysOfCover(Product product, double usage) =>
    usage <= 0 ? null : (product.quantity / usage).floor();

/// Units still expected from open purchase orders.
int onOrder(String productId, Iterable<PurchaseOrder> orders) => orders
    .where((o) => o.isOpen)
    .expand((o) => o.lines)
    .where((l) => l.productId == productId)
    .fold(0, (sum, l) => sum + l.outstanding);

/// Units to buy now. Zero while stock plus open orders stays above the reorder
/// level. Otherwise fills up to twice that level or to demand during the
/// delivery time plus [coverDays], whichever is more, in full packs.
int suggestedOrder(
  Product product, {
  required int incoming,
  required double usage,
  required int leadDays,
  int coverDays = 14,
}) {
  final available = product.quantity + incoming;
  if (available > product.reorderLevel) return 0;
  final demand = (usage * (leadDays + coverDays)).ceil();
  final target = demand > product.reorderLevel * 2
      ? demand
      : product.reorderLevel * 2;
  final missing = target - available;
  if (missing <= 0) return 0;
  return (missing / product.packSize).ceil() * product.packSize;
}

class ReorderLine {
  const ReorderLine(this.product, this.units, this.incoming, this.coverDays);

  final Product product;
  final int units;
  final int incoming;

  /// Days of cover left, null without recent usage.
  final int? coverDays;

  double get cost => (units * product.cost * 100).round() / 100;
}

/// What to buy, grouped by supplier id. Products without a supplier use `''`.
Map<String, List<ReorderLine>> reorderPlan({
  required Iterable<Product> products,
  required Iterable<Movement> movements,
  required Iterable<PurchaseOrder> orders,
  required Iterable<Supplier> suppliers,
  required DateTime now,
  int coverDays = 14,
}) {
  final lead = {for (final s in suppliers) s.id: s.leadDays};
  final plan = <String, List<ReorderLine>>{};
  for (final product in lowStock(products)) {
    final incoming = onOrder(product.id, orders);
    final usage = dailyUsage(product.id, movements, now);
    final units = suggestedOrder(
      product,
      incoming: incoming,
      usage: usage,
      leadDays: lead[product.supplierId] ?? 7,
      coverDays: coverDays,
    );
    if (units == 0) continue;
    final key = lead.containsKey(product.supplierId) ? product.supplierId! : '';
    plan
        .putIfAbsent(key, () => [])
        .add(
          ReorderLine(product, units, incoming, daysOfCover(product, usage)),
        );
  }
  return plan;
}
