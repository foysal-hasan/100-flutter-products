import 'package:stockroom/core/core.dart';

const productCategories = [
  'Fasteners',
  'Tools',
  'Electrical',
  'Safety',
  'Paint',
];

/// Physical place that holds stock.
class Location extends Entity {
  const Location({required this.id, required this.name, required this.kind});

  @override
  final String id;
  final String name;
  final LocationKind kind;

  @override
  List<Object?> get props => [id, name, kind];
}

enum LocationKind {
  warehouse('Warehouse', Icons.warehouse_outlined),
  shop('Shop floor', Icons.storefront_outlined),
  vehicle('Vehicle', Icons.local_shipping_outlined);

  const LocationKind(this.label, this.icon);

  final String label;
  final IconData icon;
}

class Product extends Entity {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.category,
    required this.bin,
    required this.stock,
    required this.reorderLevel,
    required this.cost,
    required this.price,
    this.supplierId,
    this.packSize = 1,
  });

  @override
  final String id;
  final String name;
  final String sku;
  final String category;

  /// Shelf position in the main warehouse, for example `A-04`.
  final String bin;

  /// Units per location id.
  final Map<String, int> stock;
  final int reorderLevel;

  /// Moving average purchase cost per unit.
  final double cost;
  final double price;
  final String? supplierId;

  /// Purchase orders are rounded up to full packs.
  final int packSize;

  int get quantity => stock.values.fold(0, (sum, units) => sum + units);
  int at(String locationId) => stock[locationId] ?? 0;

  double get costValue => _cents(quantity * cost);
  double get retailValue => _cents(quantity * price);
  double get margin => price <= 0 ? 0 : (price - cost) / price;
  bool get isOut => quantity == 0;
  bool get isLow => quantity <= reorderLevel;

  /// Shelf fill relative to three times the reorder level.
  double get fill =>
      reorderLevel == 0 ? 1 : (quantity / (reorderLevel * 3)).clamp(0.0, 1.0);

  static double _cents(double value) => (value * 100).round() / 100;

  bool matches(String query) =>
      '$name $sku $bin'.toLowerCase().contains(query.toLowerCase());

  Product copyWith({Map<String, int>? stock, double? cost}) => Product(
    id: id,
    name: name,
    sku: sku,
    category: category,
    bin: bin,
    stock: stock ?? this.stock,
    reorderLevel: reorderLevel,
    cost: cost ?? this.cost,
    price: price,
    supplierId: supplierId,
    packSize: packSize,
  );

  /// Cost after buying [units] at [unitCost], averaged over stock on hand.
  double averageCostAfter(int units, double unitCost) {
    final total = quantity + units;
    if (total <= 0) return cost;
    final value = quantity * cost + units * unitCost;
    return (value / total * 10000).round() / 10000;
  }

  @override
  List<Object?> get props => [
    id,
    name,
    sku,
    category,
    bin,
    stock,
    reorderLevel,
    cost,
    price,
    supplierId,
    packSize,
  ];
}

enum StockFilter {
  all('Any stock'),
  low('Low'),
  out('Out of stock'),
  healthy('Healthy');

  const StockFilter(this.label);

  final String label;

  bool accepts(Product p) => switch (this) {
    all => true,
    low => p.isLow && !p.isOut,
    out => p.isOut,
    healthy => !p.isLow,
  };
}

enum ProductSort {
  bin('Bin'),
  name('Name'),
  quantity('Lowest stock'),
  value('Highest value');

  const ProductSort(this.label);

  final String label;

  int compare(Product a, Product b) => switch (this) {
    bin => a.bin.compareTo(b.bin),
    name => a.name.compareTo(b.name),
    quantity => a.fill.compareTo(b.fill),
    value => b.costValue.compareTo(a.costValue),
  };
}

/// Products at or below their reorder level, most depleted first.
List<Product> lowStock(Iterable<Product> products) =>
    products.where((p) => p.isLow).toList()
      ..sort((a, b) => a.fill.compareTo(b.fill));
