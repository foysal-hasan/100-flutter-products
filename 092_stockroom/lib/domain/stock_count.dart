import 'package:stockroom/core/core.dart';

import 'movement.dart';
import 'product.dart';

enum CountStatus {
  counting('Counting'),
  review('In review'),
  posted('Posted');

  const CountStatus(this.label);

  final String label;
}

class CountLine extends Equatable {
  const CountLine({
    required this.productId,
    required this.name,
    required this.bin,
    required this.expected,
    this.counted,
  });

  final String productId;
  final String name;
  final String bin;

  /// Book stock when the count started.
  final int expected;

  /// Null until someone counted this shelf.
  final int? counted;

  int get variance => counted == null ? 0 : counted! - expected;

  CountLine withCount(int? counted) => CountLine(
    productId: productId,
    name: name,
    bin: bin,
    expected: expected,
    counted: counted,
  );

  @override
  List<Object?> get props => [productId, name, bin, expected, counted];
}

class StockCount extends Entity {
  const StockCount({
    required this.id,
    required this.number,
    required this.locationId,
    required this.lines,
    required this.startedAt,
    required this.countedBy,
    this.status = CountStatus.counting,
  });

  @override
  final String id;
  final String number;
  final String locationId;
  final List<CountLine> lines;
  final DateTime startedAt;
  final String countedBy;
  final CountStatus status;

  int get countedLines => lines.where((l) => l.counted != null).length;
  bool get isComplete => lines.isNotEmpty && countedLines == lines.length;
  List<CountLine> get differences =>
      lines.where((l) => l.variance != 0).toList();

  /// Share of counted lines that matched the books.
  double get accuracy => countedLines == 0
      ? 0
      : (countedLines - differences.length) / countedLines;

  StockCount setCount(String productId, int? counted) => _with(
    lines: [
      for (final l in lines)
        l.productId == productId ? l.withCount(counted) : l,
    ],
  );

  StockCount withStatus(CountStatus status) => _with(status: status);

  StockCount _with({List<CountLine>? lines, CountStatus? status}) => StockCount(
    id: id,
    number: number,
    locationId: locationId,
    lines: lines ?? this.lines,
    startedAt: startedAt,
    countedBy: countedBy,
    status: status ?? this.status,
  );

  /// Corrections to post. The variance is applied, not the counted number, so
  /// movements recorded since the count began stay intact.
  List<Movement> corrections({
    required String actor,
    required DateTime now,
    required String Function() id,
  }) => [
    for (final line in differences)
      Movement(
        id: id(),
        productId: line.productId,
        productName: line.name,
        type: MovementType.adjustment,
        quantity: line.variance,
        reason: 'Count',
        date: now,
        locationId: locationId,
        actor: actor,
        reference: number,
      ),
  ];

  @override
  List<Object?> get props => [
    id,
    number,
    locationId,
    lines,
    startedAt,
    countedBy,
    status,
  ];
}

/// Value of all differences at cost; negative means stock is missing.
double varianceValue(StockCount count, Iterable<Product> products) {
  final cost = {for (final p in products) p.id: p.cost};
  final value = count.lines.fold<double>(
    0,
    (sum, l) => sum + l.variance * (cost[l.productId] ?? 0),
  );
  return (value * 100).round() / 100;
}
