import 'package:tablevine/core/core.dart' show Entity, Equatable;

/// A room or terrace with its own tables.
class SeatingArea extends Equatable {
  const SeatingArea({
    required this.name,
    required this.isOutdoor,
    required this.tables,
  });

  final String name;
  final bool isOutdoor;

  /// Seats of every table.
  final List<int> tables;

  @override
  List<Object?> get props => [name, isOutdoor, tables];
}

class MenuHighlight extends Equatable {
  const MenuHighlight({
    required this.course,
    required this.name,
    required this.detail,
    required this.price,
  });

  final String course;
  final String name;
  final String detail;

  /// Cents.
  final int price;

  @override
  List<Object?> get props => [course, name, detail, price];
}

class GuestReview extends Equatable {
  const GuestReview({
    required this.author,
    required this.stars,
    required this.daysAgo,
    required this.text,
  });

  final String author;
  final int stars;
  final int daysAgo;
  final String text;

  @override
  List<Object?> get props => [author, stars, daysAgo, text];
}

class Venue extends Entity {
  const Venue({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.area,
    required this.about,
    required this.chef,
    required this.dressCode,
    required this.rating,
    required this.reviewCount,
    required this.priceLevel,
    required this.color,
    required this.scene,
    required this.closedWeekdays,
    required this.servesLunch,
    required this.depositPerGuest,
    required this.freeCancelHours,
    required this.seating,
    required this.menu,
    required this.reviews,
    this.isSaved = false,
    this.privateNote = '',
  });

  @override
  final String id;
  final String name;
  final String cuisine;
  final String area;
  final String about;
  final String chef;
  final String dressCode;
  final double rating;
  final int reviewCount;

  /// 1 to 4.
  final int priceLevel;
  final int color;

  /// Illustration key.
  final String scene;

  /// 1 is Monday.
  final List<int> closedWeekdays;
  final bool servesLunch;

  /// Cents charged per guest for a late cancellation, zero for none.
  final int depositPerGuest;

  /// Hours before the booking until cancelling is free.
  final int freeCancelHours;
  final List<SeatingArea> seating;
  final List<MenuHighlight> menu;
  final List<GuestReview> reviews;
  final bool isSaved;
  final String privateNote;

  bool isOpenOn(DateTime day) => !closedWeekdays.contains(day.weekday);

  bool get hasOutdoor => seating.any((a) => a.isOutdoor);

  /// Seats of the largest table.
  int get maxParty => seating
      .expand((a) => a.tables)
      .fold(0, (max, seats) => seats > max ? seats : max);

  Venue copyWith({bool? isSaved, String? privateNote}) => Venue(
    id: id,
    name: name,
    cuisine: cuisine,
    area: area,
    about: about,
    chef: chef,
    dressCode: dressCode,
    rating: rating,
    reviewCount: reviewCount,
    priceLevel: priceLevel,
    color: color,
    scene: scene,
    closedWeekdays: closedWeekdays,
    servesLunch: servesLunch,
    depositPerGuest: depositPerGuest,
    freeCancelHours: freeCancelHours,
    seating: seating,
    menu: menu,
    reviews: reviews,
    isSaved: isSaved ?? this.isSaved,
    privateNote: privateNote ?? this.privateNote,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    cuisine,
    area,
    about,
    chef,
    dressCode,
    rating,
    reviewCount,
    priceLevel,
    color,
    scene,
    closedWeekdays,
    servesLunch,
    depositPerGuest,
    freeCancelHours,
    seating,
    menu,
    reviews,
    isSaved,
    privateNote,
  ];
}
