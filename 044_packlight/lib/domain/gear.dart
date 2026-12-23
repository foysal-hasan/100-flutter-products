import 'package:packlight/core/core.dart';

import 'trip.dart';

/// An owned thing with its real weight.
class Gear extends Entity {
  const Gear({
    required this.id,
    required this.name,
    required this.category,
    required this.grams,
    this.millilitres = 0,
    this.restriction = Restriction.none,
    this.note = '',
  });

  @override
  final String id;
  final String name;
  final ItemCategory category;
  final int grams;
  final int millilitres;
  final Restriction restriction;
  final String note;

  PackItem toItem({required String id, String? luggageId, int quantity = 1}) =>
      PackItem(
        id: id,
        name: name,
        category: category,
        grams: grams,
        quantity: quantity,
        luggageId: luggageId,
        millilitres: millilitres,
        restriction: restriction,
        gearId: this.id,
      );

  @override
  List<Object?> get props => [
    id, name, category, grams, millilitres, restriction, note, //
  ];
}

/// How often something was packed and actually used, by item name.
class UsageRecord extends Equatable {
  const UsageRecord({required this.packed, required this.used});

  factory UsageRecord.of(String name, List<Trip> trips) {
    final answers = [
      for (final t in trips.where((t) => t.isReviewed))
        for (final i in t.items)
          if (i.name.toLowerCase() == name.toLowerCase() && i.wasUsed != null)
            i.wasUsed!,
    ];
    return UsageRecord(
      packed: answers.length,
      used: answers.where((u) => u).length,
    );
  }

  final int packed;
  final int used;

  int get unused => packed - used;

  /// Carried at least twice and never used.
  bool get isDeadWeight => packed >= 2 && used == 0;

  @override
  List<Object?> get props => [packed, used];
}

enum GearSort { name, heaviest, mostUsed }

List<Gear> filterGear(
  List<Gear> all, {
  String query = '',
  ItemCategory? category,
  GearSort sort = GearSort.name,
  List<Trip> trips = const [],
}) {
  final found = all
      .where(
        (g) =>
            (category == null || g.category == category) &&
            '${g.name} ${g.note}'.toLowerCase().contains(
              query.trim().toLowerCase(),
            ),
      )
      .toList();
  final uses = sort == GearSort.mostUsed
      ? {for (final g in found) g.id: UsageRecord.of(g.name, trips).used}
      : const <String, int>{};
  return found..sort(
    (a, b) => switch (sort) {
      GearSort.name => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      GearSort.heaviest => b.grams.compareTo(a.grams),
      GearSort.mostUsed => uses[b.id]!.compareTo(uses[a.id]!),
    },
  );
}

/// A reusable list for one kind of trip.
class PackTemplate extends Entity {
  const PackTemplate({
    required this.id,
    required this.name,
    required this.type,
    required this.summary,
    required this.items,
  });

  @override
  final String id;
  final String name;
  final String type;
  final String summary;
  final List<PackItem> items;

  int get grams => items.fold(0, (sum, i) => sum + i.totalGrams);

  PackTemplate copyWith({String? name, List<PackItem>? items}) => PackTemplate(
    id: id,
    name: name ?? this.name,
    type: type,
    summary: summary,
    items: items ?? this.items,
  );

  @override
  List<Object?> get props => [id, name, type, summary, items];
}
