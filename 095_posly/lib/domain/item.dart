import 'package:posly/core/core.dart';

const itemCategories = ['Coffee', 'Tea', 'Bakery', 'Lunch'];

/// Stock at or below this counts as low.
const lowStockLevel = 5;

class Item extends Entity {
  const Item({
    required this.id,
    required this.name,
    required this.category,
    required this.priceCents,
    this.groupIds = const [],
    this.stock,
    this.isActive = true,
  });

  @override
  final String id;
  final String name;
  final String category;
  final int priceCents;

  /// Option groups offered when the item is added.
  final List<String> groupIds;

  /// Units left, or null when stock is not tracked.
  final int? stock;

  /// Inactive items stay in old sales but leave the register.
  final bool isActive;

  bool get isSoldOut => stock != null && stock! <= 0;
  bool get isLow => stock != null && stock! <= lowStockLevel;

  /// Whether one more unit can be sold with [inTicket] units already taken.
  bool canAdd(int inTicket) => isActive && (stock == null || inTicket < stock!);

  /// Stock after selling (positive) or returning (negative) [units]. A sale is
  /// never blocked afterwards, so stock stops at zero.
  Item sold(int units) => stock == null
      ? this
      : copyWith(stock: (stock! - units).clamp(0, 1 << 30));

  Item copyWith({int? stock, bool? isActive}) => Item(
    id: id,
    name: name,
    category: category,
    priceCents: priceCents,
    groupIds: groupIds,
    stock: stock ?? this.stock,
    isActive: isActive ?? this.isActive,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    priceCents,
    groupIds,
    stock,
    isActive,
  ];
}

class ItemOption extends Equatable {
  const ItemOption(this.name, [this.priceCents = 0]);

  final String name;
  final int priceCents;

  @override
  List<Object?> get props => [name, priceCents];
}

/// Choices such as size or milk.
class OptionGroup extends Entity {
  const OptionGroup({
    required this.id,
    required this.name,
    required this.options,
    this.isSingle = true,
  });

  @override
  final String id;
  final String name;
  final List<ItemOption> options;

  /// Exactly one choice, the first by default. Otherwise any number.
  final bool isSingle;

  @override
  List<Object?> get props => [id, name, options, isSingle];
}
