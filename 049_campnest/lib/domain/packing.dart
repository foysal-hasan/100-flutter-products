import 'package:campnest/core/core.dart';

import 'booking.dart';
import 'site.dart';

const gearGroups = ['Shelter', 'Kitchen', 'Clothing', 'Safety', 'Fun'];

/// Something to pack. Items without a [bookingId] are the essentials copied
/// into every new trip list.
class GearItem extends Entity {
  const GearItem({
    required this.id,
    required this.name,
    required this.group,
    this.bookingId = '',
    this.packed = false,
  });

  @override
  final String id;
  final String name;
  final String group;
  final String bookingId;
  final bool packed;

  bool get isEssential => bookingId.isEmpty;

  GearItem copyWith({bool? packed}) => GearItem(
    id: id,
    name: name,
    group: group,
    bookingId: bookingId,
    packed: packed ?? this.packed,
  );

  @override
  List<Object?> get props => [id, name, group, bookingId, packed];
}

/// Names and groups suggested by the plot, the season and the site.
List<(String name, String group)> suggestedGear(
  Booking booking,
  Campsite site,
) {
  final month = booking.dates.start.month;
  final cold = month >= 10 || month <= 4;
  final has = site.amenities.contains;
  return [
    if (booking.plot.type == PlotType.tent) ...[
      const ('Tent, poles and pegs', 'Shelter'),
      const ('Sleeping mats', 'Shelter'),
    ],
    if (booking.plot.type != PlotType.cabin)
      (cold ? 'Winter sleeping bags' : 'Sleeping bags', 'Shelter'),
    if (booking.plot.type == PlotType.cabin) const ('Bed linen', 'Shelter'),
    if (booking.plot.type == PlotType.van)
      const ('Electric hook-up cable', 'Shelter'),
    if (!has(Amenity.water)) const ('Water, 5 L per person', 'Kitchen'),
    if (!has(Amenity.showers)) const ('Wet wipes', 'Clothing'),
    if (has(Amenity.firePit)) const ('Lighter and fire starters', 'Kitchen'),
    if (cold) const ('Thermal layers', 'Clothing'),
    if (booking.pets > 0) const ('Dog lead and bowls', 'Safety'),
    if (!has(Amenity.power)) const ('Power bank', 'Safety'),
    if (site.region.contains('River') ||
        site.region.contains('Lakes') ||
        site.region.contains('Coast'))
      const ('Swimwear and towels', 'Fun'),
  ];
}

/// Trip list: essentials first, then suggestions, without duplicates.
List<GearItem> buildPackingList(
  Booking booking,
  Campsite site,
  Iterable<GearItem> essentials,
  String Function() newId,
) {
  final seen = <String>{};
  return [
    for (final (name, group) in [
      for (final e in essentials)
        if (e.isEssential) (e.name, e.group),
      ...suggestedGear(booking, site),
    ])
      if (seen.add(name.toLowerCase()))
        GearItem(id: newId(), name: name, group: group, bookingId: booking.id),
  ];
}

enum MealSlot { breakfast, lunch, dinner }

/// A planned camp meal. [ingredients] feed the shopping list.
class Meal extends Entity {
  const Meal({
    required this.id,
    required this.bookingId,
    required this.day,
    required this.slot,
    required this.name,
    this.ingredients = const [],
  });

  @override
  final String id;
  final String bookingId;

  /// Zero is the arrival day.
  final int day;
  final MealSlot slot;
  final String name;
  final List<String> ingredients;

  @override
  List<Object?> get props => [id, bookingId, day, slot, name, ingredients];
}

/// Merges ingredients of all meals, counting repeats, sorted by name.
List<(String name, int count)> shoppingList(Iterable<Meal> meals) {
  final counts = <String, int>{};
  final labels = <String, String>{};
  for (final meal in meals) {
    for (final raw in meal.ingredients) {
      final name = raw.trim();
      if (name.isEmpty) continue;
      final key = name.toLowerCase();
      labels.putIfAbsent(key, () => name);
      counts.update(key, (n) => n + 1, ifAbsent: () => 1);
    }
  }
  return [
    for (final key in counts.keys.toList()..sort())
      (labels[key]!, counts[key]!),
  ];
}
