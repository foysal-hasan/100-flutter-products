import 'package:velour/core/core.dart';

/// Where a piece sits in a look. A dress takes the place of top and bottom.
enum LookSlot {
  outer('Outerwear'),
  dress('Dress'),
  top('Top'),
  bottom('Bottom'),
  shoes('Shoes'),
  bag('Bag');

  const LookSlot(this.label);

  final String label;
}

/// Silhouette, used to draw the garment.
enum GarmentCut {
  coat('Coats', LookSlot.outer),
  jacket('Jackets', LookSlot.outer),
  dress('Dresses', LookSlot.dress),
  shirt('Shirts', LookSlot.top),
  knit('Knitwear', LookSlot.top),
  trousers('Trousers', LookSlot.bottom),
  skirt('Skirts', LookSlot.bottom),
  boots('Shoes', LookSlot.shoes),
  bag('Bags', LookSlot.bag);

  const GarmentCut(this.label, this.slot);

  final String label;
  final LookSlot slot;

  /// Hems and sleeves can be altered; leather goods cannot.
  bool get canBeTailored => slot != LookSlot.shoes && slot != LookSlot.bag;
}

class Garment extends Entity {
  const Garment({
    required this.id,
    required this.name,
    required this.collection,
    required this.cut,
    required this.price,
    required this.colours,
    required this.stock,
    required this.headline,
    required this.description,
    required this.fabric,
    required this.care,
  });

  @override
  final String id;
  final String name;
  final String collection;
  final GarmentCut cut;
  final double price;

  /// Colour name to six-digit RGB hex.
  final Map<String, String> colours;

  /// Pieces left by size, across colours.
  final Map<String, int> stock;
  final String headline;
  final String description;
  final String fabric;
  final List<String> care;

  int left(String size) => stock[size] ?? 0;

  bool get isSoldOut => stock.values.every((n) => n <= 0);

  int colourValue(String name) =>
      0xFF000000 | int.parse(colours[name] ?? colours.values.first, radix: 16);

  Garment withStockChange(String size, int delta) => Garment(
    id: id,
    name: name,
    collection: collection,
    cut: cut,
    price: price,
    colours: colours,
    stock: {...stock, size: left(size) + delta},
    headline: headline,
    description: description,
    fabric: fabric,
    care: care,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    collection,
    cut,
    price,
    colours,
    stock,
    headline,
    description,
    fabric,
    care,
  ];
}

/// A saved piece, identified by the garment id.
class SavedItem extends Entity {
  const SavedItem(this.id);

  @override
  final String id;

  @override
  List<Object?> get props => [id];
}

enum GarmentSort {
  editorial('Our edit'),
  priceLow('Price: low to high'),
  priceHigh('Price: high to low');

  const GarmentSort(this.label);

  final String label;
}

class GarmentFilter extends Equatable {
  const GarmentFilter({
    this.query = '',
    this.collection,
    this.cut,
    this.size,
    this.sort = GarmentSort.editorial,
  });

  final String query;
  final String? collection;
  final GarmentCut? cut;
  final String? size;
  final GarmentSort sort;

  int get activeCount =>
      (collection == null ? 0 : 1) +
      (size == null ? 0 : 1) +
      (sort == GarmentSort.editorial ? 0 : 1);

  GarmentFilter copyWith({
    String? query,
    String? Function()? collection,
    GarmentCut? Function()? cut,
    String? Function()? size,
    GarmentSort? sort,
  }) => GarmentFilter(
    query: query ?? this.query,
    collection: collection == null ? this.collection : collection(),
    cut: cut == null ? this.cut : cut(),
    size: size == null ? this.size : size(),
    sort: sort ?? this.sort,
  );

  bool matches(Garment piece) {
    final text =
        '${piece.name} ${piece.collection} ${piece.cut.label} '
                '${piece.fabric} ${piece.colours.keys.join(' ')}'
            .toLowerCase();
    return (collection == null || piece.collection == collection) &&
        (cut == null || piece.cut == cut) &&
        (size == null || piece.left(size!) > 0) &&
        query.trim().toLowerCase().split(RegExp(r'\s+')).every(text.contains);
  }

  List<Garment> apply(List<Garment> pieces) {
    final results = pieces.where(matches).toList();
    return switch (sort) {
      GarmentSort.editorial => results,
      GarmentSort.priceLow =>
        results..sort((a, b) => a.price.compareTo(b.price)),
      GarmentSort.priceHigh =>
        results..sort((a, b) => b.price.compareTo(a.price)),
    };
  }

  @override
  List<Object?> get props => [query, collection, cut, size, sort];
}
