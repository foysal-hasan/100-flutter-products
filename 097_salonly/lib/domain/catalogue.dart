import 'package:salonly/core/core.dart';

enum Category {
  hair('Hair', Icons.content_cut_rounded, Color(0xFFBE185D)),
  nails('Nails', Icons.back_hand_outlined, Color(0xFFC2703D)),
  skin('Skin', Icons.spa_outlined, Color(0xFF6B8F71)),
  makeup('Makeup', Icons.brush_outlined, Color(0xFF8B5FA8));

  const Category(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// Money is held in whole cents.
class SalonService extends Entity {
  const SalonService({
    required this.id,
    required this.name,
    required this.category,
    required this.minutes,
    required this.cents,
    required this.description,
    this.aftercare = '',
    this.addOns = const [],
    this.isActive = true,
  });

  @override
  final String id;
  final String name;
  final Category category;
  final int minutes;
  final int cents;
  final String description;
  final String aftercare;
  final List<AddOn> addOns;

  /// Retired services keep their history but cannot be booked.
  final bool isActive;

  SalonService copyWith({bool? isActive}) => SalonService(
    id: id,
    name: name,
    category: category,
    minutes: minutes,
    cents: cents,
    description: description,
    aftercare: aftercare,
    addOns: addOns,
    isActive: isActive ?? this.isActive,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    category,
    minutes,
    cents,
    description,
    aftercare,
    addOns,
    isActive,
  ];
}

class AddOn extends Equatable {
  const AddOn(this.name, this.minutes, this.cents);

  final String name;
  final int minutes;
  final int cents;

  @override
  List<Object?> get props => [name, minutes, cents];
}

class Artist extends Entity {
  const Artist({
    required this.id,
    required this.name,
    required this.role,
    required this.bio,
    required this.categories,
    required this.workdays,
    this.opens = 9,
    this.closes = 18,
    this.lunch = 13,
    this.years = 5,
  });

  @override
  final String id;
  final String name;
  final String role;
  final String bio;
  final List<Category> categories;

  /// [DateTime.weekday] values.
  final List<int> workdays;
  final int opens;
  final int closes;

  /// Start hour of the one-hour lunch break.
  final int lunch;
  final int years;

  bool worksOn(DateTime day) => workdays.contains(day.weekday);

  @override
  List<Object?> get props => [
    id,
    name,
    role,
    bio,
    categories,
    workdays,
    opens,
    closes,
    lunch,
    years,
  ];
}

class Client extends Entity {
  const Client({
    required this.id,
    required this.name,
    required this.phone,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final String phone;

  /// Allergies and preferences, visible to staff.
  final String note;

  Client copyWith({String? name, String? note}) => Client(
    id: id,
    name: name ?? this.name,
    phone: phone,
    note: note ?? this.note,
  );

  @override
  List<Object?> get props => [id, name, phone, note];
}

/// Client record of the signed-in guest.
const meId = 'me';

class Review extends Entity {
  const Review({
    required this.id,
    required this.artistId,
    required this.clientId,
    required this.visitId,
    required this.serviceName,
    required this.stars,
    required this.text,
    required this.at,
  });

  @override
  final String id;
  final String artistId;
  final String clientId;
  final String visitId;
  final String serviceName;
  final int stars;
  final String text;
  final DateTime at;

  @override
  List<Object?> get props => [
    id,
    artistId,
    clientId,
    visitId,
    serviceName,
    stars,
    text,
    at,
  ];
}

/// Mean rating of [reviews], or null without any.
double? averageStars(Iterable<Review> reviews) => reviews.isEmpty
    ? null
    : reviews.fold(0, (sum, r) => sum + r.stars) / reviews.length;
