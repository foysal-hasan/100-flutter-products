import 'package:metricly/core/core.dart';

class Product extends Entity {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.cents,
    required this.stock,
    required this.weeklyUnits,
    required this.weeklyViews,
  });

  @override
  final String id;
  final String name;
  final String category;
  final int cents;
  final int stock;

  /// Units sold per week, oldest first.
  final List<int> weeklyUnits;
  final List<int> weeklyViews;

  int units(int weeks) => _last(weeklyUnits, weeks);
  int revenue(int weeks) => units(weeks) * cents;

  double viewToOrder(int weeks) {
    final views = _last(weeklyViews, weeks);
    return views == 0 ? 0 : units(weeks) / views;
  }

  /// Units of the last [weeks] weeks against the same time before.
  double? trend(int weeks) {
    final before = _last(weeklyUnits, weeks * 2) - units(weeks);
    return before == 0 ? null : (units(weeks) - before) / before;
  }

  /// Days until sold out at the pace of the last four weeks, or null when it is
  /// not selling.
  int? get daysOfStock {
    final pace = units(4) / 28;
    return pace == 0 ? null : (stock / pace).floor();
  }

  static int _last(List<int> values, int count) => values
      .skip(values.length > count ? values.length - count : 0)
      .fold(0, (sum, v) => sum + v);

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    cents,
    stock,
    weeklyUnits,
    weeklyViews,
  ];
}
