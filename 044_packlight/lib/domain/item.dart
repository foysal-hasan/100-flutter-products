import 'package:packlight/core/core.dart';

enum ItemCategory { clothing, toiletries, health, tech, documents, gear }

/// Where airlines allow an item.
enum Restriction {
  none,

  /// Lithium batteries, documents and valuables stay with the passenger.
  cabinOnly,

  /// Blades and tools travel in the hold.
  holdOnly,
}

class PackItem extends Equatable {
  const PackItem({
    required this.id,
    required this.name,
    required this.category,
    required this.grams,
    this.quantity = 1,
    this.isPacked = false,
    this.luggageId,
    this.isWorn = false,
    this.isLastMinute = false,
    this.millilitres = 0,
    this.restriction = Restriction.none,
    this.gearId,
    this.wasUsed,
  });

  final String id;
  final String name;
  final ItemCategory category;

  /// Weight of a single unit.
  final int grams;
  final int quantity;
  final bool isPacked;

  /// Bag that holds the item; null while unassigned.
  final String? luggageId;

  /// Worn on the way, so it weighs nothing in a bag.
  final bool isWorn;

  /// Needed until departure, packed on the last morning.
  final bool isLastMinute;

  /// Container size of a liquid, zero for solids.
  final int millilitres;
  final Restriction restriction;

  /// Source in the gear closet.
  final String? gearId;

  /// Answer from the trip review; null before it.
  final bool? wasUsed;

  bool get isLiquid => millilitres > 0;
  int get totalGrams => isWorn ? 0 : grams * quantity;
  String get label => quantity > 1 ? '$name x$quantity' : name;

  PackItem copyWith({
    String? id,
    int? quantity,
    bool? isPacked,
    String? luggageId,
    bool? isWorn,
    bool? wasUsed,
  }) => PackItem(
    id: id ?? this.id,
    name: name,
    category: category,
    grams: grams,
    quantity: quantity ?? this.quantity,
    isPacked: isPacked ?? this.isPacked,
    luggageId: luggageId ?? this.luggageId,
    isWorn: isWorn ?? this.isWorn,
    isLastMinute: isLastMinute,
    millilitres: millilitres,
    restriction: restriction,
    gearId: gearId,
    wasUsed: wasUsed ?? this.wasUsed,
  );

  /// Unpacked and without review, for another trip.
  PackItem fresh({required String id, String? luggageId}) => PackItem(
    id: id,
    name: name,
    category: category,
    grams: grams,
    quantity: quantity,
    luggageId: luggageId,
    isWorn: isWorn,
    isLastMinute: isLastMinute,
    millilitres: millilitres,
    restriction: restriction,
    gearId: gearId,
  );

  @override
  List<Object?> get props => [
    id, name, category, grams, quantity, isPacked, luggageId, isWorn, //
    isLastMinute, millilitres, restriction, gearId, wasUsed,
  ];
}
