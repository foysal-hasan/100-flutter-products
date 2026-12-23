import 'package:forkful/core/core.dart' show Entity, Equatable;

enum Diet {
  vegetarian('Vegetarian'),
  vegan('Vegan'),
  glutenFree('Gluten free'),
  halal('Halal');

  const Diet(this.label);

  final String label;
}

/// One choice inside an [OptionGroup]. [price] is in cents.
class DishOption extends Equatable {
  const DishOption({required this.id, required this.name, this.price = 0});

  final String id;
  final String name;
  final int price;

  @override
  List<Object?> get props => [id, name, price];
}

/// Choices such as size or extras. A group with [min] above zero is required.
class OptionGroup extends Equatable {
  const OptionGroup({
    required this.id,
    required this.name,
    required this.options,
    this.min = 0,
    this.max = 1,
  });

  final String id;
  final String name;
  final int min;
  final int max;
  final List<DishOption> options;

  bool get isRequired => min > 0;

  @override
  List<Object?> get props => [id, name, min, max, options];
}

class Dish extends Entity {
  const Dish({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.section,
    this.art = 'plate',
    this.kcal = 0,
    this.diets = const [],
    this.popular = false,
    this.soldOut = false,
    this.groups = const [],
  });

  @override
  final String id;
  final String name;
  final String description;

  /// Base price in cents.
  final int price;
  final String section;

  /// Illustration key.
  final String art;
  final int kcal;
  final List<Diet> diets;
  final bool popular;
  final bool soldOut;
  final List<OptionGroup> groups;

  bool suits(Diet? diet) =>
      diet == null ||
      diets.contains(diet) ||
      (diet == Diet.vegetarian && diets.contains(Diet.vegan));

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    section,
    art,
    kcal,
    diets,
    popular,
    soldOut,
    groups,
  ];
}

class Restaurant extends Entity {
  const Restaurant({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.about,
    required this.street,
    required this.rating,
    required this.ratingCount,
    required this.minutes,
    required this.distanceKm,
    required this.priceTier,
    required this.deliveryFee,
    required this.minOrder,
    required this.opensAt,
    required this.closesAt,
    required this.color,
    required this.favourite,
    required this.menu,
  });

  @override
  final String id;
  final String name;
  final String cuisine;
  final String about;
  final String street;
  final double rating;
  final int ratingCount;

  /// Typical delivery time.
  final int minutes;
  final double distanceKm;

  /// 1 (cheap) to 3 (premium).
  final int priceTier;

  /// Cents.
  final int deliveryFee;
  final int minOrder;

  /// Minutes after midnight. A closing time at or before [opensAt] is on the
  /// following day.
  final int opensAt;
  final int closesAt;
  final int color;
  final bool favourite;
  final List<Dish> menu;

  bool isOpenAt(DateTime time) {
    final minute = time.hour * 60 + time.minute;
    return closesAt > opensAt
        ? minute >= opensAt && minute < closesAt
        : minute >= opensAt || minute < closesAt;
  }

  /// The next moment the kitchen opens, or [time] when already open.
  DateTime nextOpening(DateTime time) {
    if (isOpenAt(time)) return time;
    final today = DateTime(
      time.year,
      time.month,
      time.day,
      opensAt ~/ 60,
      opensAt % 60,
    );
    return today.isAfter(time)
        ? today
        : DateTime(
            time.year,
            time.month,
            time.day + 1,
            opensAt ~/ 60,
            opensAt % 60,
          );
  }

  Dish? dish(String dishId) => menu.where((d) => d.id == dishId).firstOrNull;

  Restaurant copyWith({bool? favourite}) => Restaurant(
    id: id,
    name: name,
    cuisine: cuisine,
    about: about,
    street: street,
    rating: rating,
    ratingCount: ratingCount,
    minutes: minutes,
    distanceKm: distanceKm,
    priceTier: priceTier,
    deliveryFee: deliveryFee,
    minOrder: minOrder,
    opensAt: opensAt,
    closesAt: closesAt,
    color: color,
    favourite: favourite ?? this.favourite,
    menu: menu,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    cuisine,
    about,
    street,
    rating,
    ratingCount,
    minutes,
    distanceKm,
    priceTier,
    deliveryFee,
    minOrder,
    opensAt,
    closesAt,
    color,
    favourite,
    menu,
  ];
}
