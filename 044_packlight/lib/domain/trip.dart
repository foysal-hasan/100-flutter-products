import 'package:packlight/core/core.dart';

import 'item.dart';
import 'luggage.dart';

export 'item.dart';
export 'luggage.dart';

const tripTypes = ['Beach', 'City break', 'Business', 'Hiking', 'Winter'];

/// Something to do at home before leaving.
class PrepTask extends Equatable {
  const PrepTask({
    required this.id,
    required this.title,
    required this.daysBefore,
    this.isDone = false,
  });

  final String id;
  final String title;

  /// Due this many days before departure.
  final int daysBefore;
  final bool isDone;

  PrepTask toggled() =>
      PrepTask(id: id, title: title, daysBefore: daysBefore, isDone: !isDone);

  @override
  List<Object?> get props => [id, title, daysBefore, isDone];
}

enum TripPhase { planning, away, home }

class Trip extends Entity {
  const Trip({
    required this.id,
    required this.name,
    required this.type,
    required this.departs,
    required this.nights,
    this.low = 12,
    this.high = 22,
    this.luggage = const [],
    this.items = const [],
    this.tasks = const [],
    this.isReviewed = false,
    this.isReturning = false,
  });

  @override
  final String id;
  final String name;
  final String type;
  final DateTime departs;
  final int nights;

  /// Expected temperatures in degrees Celsius.
  final int low;
  final int high;
  final List<Luggage> luggage;
  final List<PackItem> items;
  final List<PrepTask> tasks;
  final bool isReviewed;

  /// Repacking for the way home: ticks were cleared once at the destination.
  final bool isReturning;

  DateTime get returns =>
      DateTime(departs.year, departs.month, departs.day + nights);

  TripPhase phase(DateTime now) => now.dateOnly.isBefore(departs.dateOnly)
      ? TripPhase.planning
      : now.dateOnly.isAfter(returns)
      ? TripPhase.home
      : TripPhase.away;

  int daysUntil(DateTime now) => DateTime.utc(
    departs.year,
    departs.month,
    departs.day,
  ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;

  int get packedCount => items.where((i) => i.isPacked).length;
  double get progress => items.isEmpty ? 0 : packedCount / items.length;
  int get itemGrams => items.fold(0, (sum, i) => sum + i.totalGrams);

  Luggage? bag(String? id) => luggage.where((l) => l.id == id).firstOrNull;
  List<PackItem> itemsIn(String luggageId) =>
      items.where((i) => i.luggageId == luggageId && !i.isWorn).toList();

  /// Estimated weight of a bag with its contents.
  int gramsOf(Luggage bag) =>
      bag.tareGrams + itemsIn(bag.id).fold(0, (sum, i) => sum + i.totalGrams);

  int spareOf(Luggage bag) => bag.limitGrams - gramsOf(bag);
  double loadOf(Luggage bag) =>
      bag.limitGrams <= 0 ? 0 : gramsOf(bag) / bag.limitGrams;

  int gramsIn(ItemCategory category, {String? luggageId}) => items
      .where(
        (i) =>
            i.category == category &&
            (luggageId == null || i.luggageId == luggageId),
      )
      .fold(0, (sum, i) => sum + i.totalGrams);

  Trip copyWith({
    String? name,
    DateTime? departs,
    int? nights,
    int? low,
    int? high,
    List<Luggage>? luggage,
    List<PackItem>? items,
    List<PrepTask>? tasks,
    bool? isReviewed,
    bool? isReturning,
  }) => Trip(
    id: id,
    name: name ?? this.name,
    type: type,
    departs: departs ?? this.departs,
    nights: nights ?? this.nights,
    low: low ?? this.low,
    high: high ?? this.high,
    luggage: luggage ?? this.luggage,
    items: items ?? this.items,
    tasks: tasks ?? this.tasks,
    isReviewed: isReviewed ?? this.isReviewed,
    isReturning: isReturning ?? this.isReturning,
  );

  /// Adds [item], or replaces the one with the same id.
  Trip withItem(PackItem item) => copyWith(
    items: items.any((i) => i.id == item.id)
        ? [for (final i in items) i.id == item.id ? item : i]
        : [...items, item],
  );

  Trip withoutItem(String id) =>
      copyWith(items: items.where((i) => i.id != id).toList());

  Trip toggle(String itemId) => copyWith(
    items: [
      for (final i in items)
        i.id == itemId ? i.copyWith(isPacked: !i.isPacked) : i,
    ],
  );

  Trip withBag(Luggage bag) => copyWith(
    luggage: luggage.any((l) => l.id == bag.id)
        ? [for (final l in luggage) l.id == bag.id ? bag : l]
        : [...luggage, bag],
  );

  /// Removes a bag; its contents move to the first remaining bag. The last bag
  /// cannot be removed.
  Trip withoutBag(String id) {
    final rest = luggage.where((l) => l.id != id).toList();
    if (rest.isEmpty) return this;
    return copyWith(
      luggage: rest,
      items: [
        for (final i in items)
          i.luggageId == id ? i.copyWith(luggageId: rest.first.id) : i,
      ],
    );
  }

  /// Starts packing for the way home.
  Trip startReturn() => copyWith(
    isReturning: true,
    items: [for (final i in items) i.copyWith(isPacked: false)],
  );

  Trip withTask(PrepTask task) => copyWith(
    tasks: [...tasks.where((t) => t.id != task.id), task]
      ..sort((a, b) => b.daysBefore.compareTo(a.daysBefore)),
  );

  /// Stores which items were used. Unlisted items count as unused.
  Trip reviewed(Set<String> usedIds) => copyWith(
    isReviewed: true,
    items: [for (final i in items) i.copyWith(wasUsed: usedIds.contains(i.id))],
  );

  @override
  List<Object?> get props => [
    id, name, type, departs, nights, low, high, luggage, items, tasks, //
    isReviewed, isReturning,
  ];
}
