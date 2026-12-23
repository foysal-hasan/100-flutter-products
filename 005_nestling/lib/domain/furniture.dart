import 'package:nestling/core/core.dart';

enum FurnitureKind {
  sofa('Sofas'),
  armchair('Armchairs'),
  coffeeTable('Coffee tables'),
  diningTable('Dining tables'),
  bench('Benches'),
  chair('Chairs'),
  desk('Desks'),
  bed('Beds'),
  nightstand('Nightstands'),
  wardrobe('Wardrobes'),
  bookcase('Bookcases'),
  sideboard('Sideboards'),
  floorLamp('Lamps'),
  rug('Rugs');

  const FurnitureKind(this.label);

  final String label;

  /// Rugs lie under other pieces.
  bool get isFlat => this == rug;
}

/// A delivery box in centimetres.
class Parcel extends Equatable {
  const Parcel(this.length, this.width, this.height);

  final int length;
  final int width;
  final int height;

  /// Shortest side first.
  List<int> get sides => [length, width, height]..sort();

  @override
  List<Object?> get props => [length, width, height];
}

class Part extends Equatable {
  const Part({required this.code, required this.name, required this.count});

  final String code;
  final String name;
  final int count;

  @override
  List<Object?> get props => [code, name, count];
}

class AssemblyStep extends Equatable {
  const AssemblyStep({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  List<Object?> get props => [title, detail];
}

class Furniture extends Entity {
  const Furniture({
    required this.id,
    required this.name,
    required this.room,
    required this.kind,
    required this.price,
    required this.material,
    required this.finishes,
    required this.widthCm,
    required this.depthCm,
    required this.heightCm,
    required this.weightKg,
    required this.leadDays,
    required this.assemblyMinutes,
    required this.parcels,
    required this.description,
    this.parts = const [],
    this.steps = const [],
  });

  @override
  final String id;
  final String name;
  final String room;
  final FurnitureKind kind;
  final double price;

  /// Name of what the finishes are, for example `Linen`.
  final String material;

  /// Finish name to six-digit RGB hex.
  final Map<String, String> finishes;
  final int widthCm;
  final int depthCm;
  final int heightCm;
  final int weightKg;

  /// Days until it can leave the workshop; zero when it is in stock.
  final int leadDays;
  final int assemblyMinutes;
  final List<Parcel> parcels;
  final String description;
  final List<Part> parts;
  final List<AssemblyStep> steps;

  int finishValue(String name) =>
      0xFF000000 |
      int.parse(finishes[name] ?? finishes.values.first, radix: 16);

  @override
  List<Object?> get props => [
    id,
    name,
    room,
    kind,
    price,
    material,
    finishes,
    widthCm,
    depthCm,
    heightCm,
    weightKg,
    leadDays,
    assemblyMinutes,
    parcels,
    description,
    parts,
    steps,
  ];
}

/// A saved piece, identified by the furniture id.
class SavedItem extends Entity {
  const SavedItem(this.id);

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

enum FurnitureSort {
  featured('Featured'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low'),
  narrow('Narrowest first');

  const FurnitureSort(this.label);

  final String label;
}

class FurnitureFilter extends Equatable {
  const FurnitureFilter({
    this.query = '',
    this.room,
    this.maxWidthCm,
    this.maxPrice = priceCeiling,
    this.onlyInStock = false,
    this.sort = FurnitureSort.featured,
  });

  static const priceCeiling = 1500.0;

  final String query;
  final String? room;
  final int? maxWidthCm;
  final double maxPrice;
  final bool onlyInStock;
  final FurnitureSort sort;

  /// Filters set in the sheet; the room has its own chips.
  int get activeCount =>
      (maxWidthCm == null ? 0 : 1) +
      (maxPrice < priceCeiling ? 1 : 0) +
      (onlyInStock ? 1 : 0) +
      (sort == FurnitureSort.featured ? 0 : 1);

  FurnitureFilter copyWith({
    String? query,
    String? Function()? room,
    int? Function()? maxWidthCm,
    double? maxPrice,
    bool? onlyInStock,
    FurnitureSort? sort,
  }) => FurnitureFilter(
    query: query ?? this.query,
    room: room == null ? this.room : room(),
    maxWidthCm: maxWidthCm == null ? this.maxWidthCm : maxWidthCm(),
    maxPrice: maxPrice ?? this.maxPrice,
    onlyInStock: onlyInStock ?? this.onlyInStock,
    sort: sort ?? this.sort,
  );

  bool matches(Furniture piece) {
    final text =
        '${piece.name} ${piece.kind.label} ${piece.room} ${piece.material} '
                '${piece.finishes.keys.join(' ')}'
            .toLowerCase();
    return (room == null || piece.room == room) &&
        (maxWidthCm == null || piece.widthCm <= maxWidthCm!) &&
        piece.price <= maxPrice &&
        (!onlyInStock || piece.leadDays == 0) &&
        query.trim().toLowerCase().split(RegExp(r'\s+')).every(text.contains);
  }

  List<Furniture> apply(List<Furniture> pieces) {
    final results = pieces.where(matches).toList();
    return switch (sort) {
      FurnitureSort.featured => results,
      FurnitureSort.priceLow =>
        results..sort((a, b) => a.price.compareTo(b.price)),
      FurnitureSort.priceHigh =>
        results..sort((a, b) => b.price.compareTo(a.price)),
      FurnitureSort.narrow =>
        results..sort((a, b) => a.widthCm.compareTo(b.widthCm)),
    };
  }

  @override
  List<Object?> get props => [
    query,
    room,
    maxWidthCm,
    maxPrice,
    onlyInStock,
    sort,
  ];
}
