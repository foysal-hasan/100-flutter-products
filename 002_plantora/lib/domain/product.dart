import 'package:plantora/core/core.dart';

/// Anything the shop sells.
abstract class Product extends Entity {
  const Product();

  String get name;
  String get description;
  double get price;
  int get stock;
}

enum SupplyKind {
  soil('Soil'),
  feed('Plant food'),
  pot('Pots'),
  tool('Tools'),
  protection('Protection');

  const SupplyKind(this.label);

  final String label;
}

class Supply extends Product {
  const Supply({
    required this.id,
    required this.name,
    required this.kind,
    required this.size,
    required this.price,
    required this.stock,
    required this.color,
    required this.description,
    required this.usage,
  });

  @override
  final String id;
  @override
  final String name;
  final SupplyKind kind;
  final String size;
  @override
  final double price;
  @override
  final int stock;
  final int color;
  @override
  final String description;
  final String usage;

  Supply withStock(int stock) => Supply(
    id: id,
    name: name,
    kind: kind,
    size: size,
    price: price,
    stock: stock,
    color: color,
    description: description,
    usage: usage,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    kind,
    size,
    price,
    stock,
    color,
    description,
    usage,
  ];
}

/// A saved product, identified by the product id.
class SavedItem extends Entity {
  const SavedItem(this.id);

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}
