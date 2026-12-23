import 'package:stockroom/core/core.dart';

import 'movement.dart';
import 'product.dart';

enum AbcClass { a, b, c }

/// Ranks products by the cost value of what left stock in the last [days] days.
/// A covers the first 80% of that value, B the next 15%, C the rest and
/// everything that did not move.
Map<AbcClass, List<Product>> abcAnalysis(
  Iterable<Product> products,
  Iterable<Movement> movements,
  DateTime now, {
  int days = 90,
}) {
  final from = now.subtract(Duration(days: days));
  final used = <String, int>{};
  for (final m in movements) {
    if (m.type == MovementType.stockOut && m.date.isAfter(from)) {
      used[m.productId] = (used[m.productId] ?? 0) + m.quantity;
    }
  }
  double value(Product p) => (used[p.id] ?? 0) * p.cost;
  final ranked = [...products]..sort((a, b) => value(b).compareTo(value(a)));
  final total = ranked.fold<double>(0, (sum, p) => sum + value(p));
  final result = {for (final c in AbcClass.values) c: <Product>[]};
  var running = 0.0;
  for (final p in ranked) {
    // The product that crosses a border still belongs to the higher class.
    final share = total == 0 ? 1.0 : running / total;
    final group = value(p) == 0
        ? AbcClass.c
        : share < 0.8
        ? AbcClass.a
        : share < 0.95
        ? AbcClass.b
        : AbcClass.c;
    result[group]!.add(p);
    running += value(p);
  }
  return result;
}

/// Products in stock that nobody took for [days] days, most money first.
List<Product> deadStock(
  Iterable<Product> products,
  Iterable<Movement> movements,
  DateTime now, {
  int days = 60,
}) {
  final from = now.subtract(Duration(days: days));
  final moved = {
    for (final m in movements)
      if (m.type == MovementType.stockOut && m.date.isAfter(from)) m.productId,
  };
  return products.where((p) => !p.isOut && !moved.contains(p.id)).toList()
    ..sort((a, b) => b.costValue.compareTo(a.costValue));
}

/// Units in and out per day for the last [days] days, oldest first.
List<(DateTime, int, int)> dailyFlow(
  Iterable<Movement> movements,
  DateTime now, {
  int days = 7,
}) => [
  for (var back = days - 1; back >= 0; back--)
    () {
      final day = DateTime(now.year, now.month, now.day - back);
      final own = movements.where((m) => m.date.isSameDay(day));
      return (
        day,
        own.fold(0, (s, m) => m.signedQuantity > 0 ? s + m.signedQuantity : s),
        own.fold(0, (s, m) => m.signedQuantity < 0 ? s - m.signedQuantity : s),
      );
    }(),
];

String stockCsv(Iterable<Product> products, Iterable<Location> locations) {
  String cell(Object value) {
    var text = '$value';
    if (RegExp(r'^[=+\-@]').hasMatch(text)) text = "'$text";
    return RegExp('[",\n]').hasMatch(text)
        ? '"${text.replaceAll('"', '""')}"'
        : text;
  }

  return [
    [
      'SKU',
      'Name',
      'Category',
      'Bin',
      for (final l in locations) l.name,
      'Total',
      'Unit cost',
      'Value',
    ].map(cell).join(','),
    for (final p in products)
      [
        p.sku,
        p.name,
        p.category,
        p.bin,
        for (final l in locations) p.at(l.id),
        p.quantity,
        p.cost.toStringAsFixed(4),
        p.costValue.toStringAsFixed(2),
      ].map(cell).join(','),
  ].join('\n');
}
