import 'food_order.dart';

/// Spending summary over delivered orders, in cents.
class SpendInsights {
  const SpendInsights({
    required this.months,
    required this.byCuisine,
    required this.topRestaurants,
    required this.orderCount,
    required this.saved,
  });

  factory SpendInsights.from(
    List<FoodOrder> orders,
    DateTime now, {
    int monthCount = 6,
  }) {
    final first = DateTime(now.year, now.month - monthCount + 1);
    final done = orders
        .where(
          (o) =>
              o.stageAt(now) == OrderStage.delivered &&
              !o.placedAt.isBefore(first),
        )
        .toList();
    int paid(FoodOrder o) => o.total - o.refunded;
    final cuisines = <String, int>{};
    final places = <String, (String, int)>{};
    for (final o in done) {
      cuisines.update(o.cuisine, (v) => v + paid(o), ifAbsent: () => paid(o));
      final (_, count) = places[o.restaurantId] ?? ('', 0);
      places[o.restaurantId] = (o.restaurantName, count + 1);
    }
    return SpendInsights(
      months: [
        for (var i = 0; i < monthCount; i++)
          () {
            final month = DateTime(first.year, first.month + i);
            return (
              month,
              done
                  .where(
                    (o) =>
                        o.placedAt.year == month.year &&
                        o.placedAt.month == month.month,
                  )
                  .fold(0, (sum, o) => sum + paid(o)),
            );
          }(),
      ],
      byCuisine: cuisines.entries.map((e) => (e.key, e.value)).toList()
        ..sort((a, b) => b.$2.compareTo(a.$2)),
      topRestaurants:
          places.entries
              .map((e) => (id: e.key, name: e.value.$1, orders: e.value.$2))
              .toList()
            ..sort((a, b) => b.orders.compareTo(a.orders)),
      orderCount: done.length,
      saved: done.fold(0, (sum, o) => sum + o.discount),
    );
  }

  final List<(DateTime, int)> months;
  final List<(String, int)> byCuisine;
  final List<({String id, String name, int orders})> topRestaurants;
  final int orderCount;
  final int saved;

  int get total => months.fold(0, (sum, m) => sum + m.$2);
  int get average => orderCount == 0 ? 0 : (total / orderCount).round();
  int get thisMonth => months.last.$2;
  int get lastMonth => months.length < 2 ? 0 : months[months.length - 2].$2;
}
