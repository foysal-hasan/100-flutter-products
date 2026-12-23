import 'package:brewhouse/core/core.dart' show Entity;

class MenuItem extends Entity {
  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.note,
    required this.description,
    required this.price,
    required this.color,
    required this.art,
    required this.caffeine,
    required this.kcal,
    this.takesMilk = false,
    this.containsDairy = false,
    this.isSeasonal = false,
    this.soldOutAt = const [],
  });

  static const food = 'Bakery';
  static const categories = ['Espresso', 'Iced', 'Filter', 'Tea', food];

  @override
  final String id;
  final String name;
  final String category;

  /// One line shown on cards.
  final String note;
  final String description;

  /// Cents for a small cup or one piece.
  final int price;
  final int color;

  /// Illustration key.
  final String art;

  /// Milligrams in a medium cup.
  final int caffeine;

  /// Without milk, syrup and sugar.
  final int kcal;
  final bool takesMilk;

  /// For food; drinks depend on the chosen milk.
  final bool containsDairy;
  final bool isSeasonal;

  /// Ids of stores that ran out today.
  final List<String> soldOutAt;

  bool get isDrink => category != food;

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    return name.toLowerCase().contains(q) ||
        note.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q);
  }

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    note,
    description,
    price,
    color,
    art,
    caffeine,
    kcal,
    takesMilk,
    containsDairy,
    isSeasonal,
    soldOutAt,
  ];
}
