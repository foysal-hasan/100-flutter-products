import 'package:meetcircle/core/core.dart';

import 'meetup.dart';
import 'place.dart';

enum When {
  any('Any time'),
  today('Today'),
  tomorrow('Tomorrow'),
  weekend('This weekend'),
  week('Next 7 days');

  const When(this.label);

  final String label;

  bool contains(DateTime at, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int offset) =>
        DateTime(today.year, today.month, today.day + offset);
    bool between(DateTime from, DateTime to) =>
        !at.isBefore(from) && at.isBefore(to);
    switch (this) {
      case When.any:
        return true;
      case When.today:
        return between(today, day(1));
      case When.tomorrow:
        return between(day(1), day(2));
      case When.week:
        return between(today, day(7));
      case When.weekend:
        // On Sunday the current weekend is still going on.
        final saturday = now.weekday == DateTime.sunday
            ? -1
            : DateTime.saturday - now.weekday;
        return between(day(saturday), day(saturday + 2));
    }
  }
}

enum EventSort {
  soonest('Soonest'),
  nearest('Nearest'),
  popular('Most popular');

  const EventSort(this.label);

  final String label;
}

class EventFilter extends Equatable {
  const EventFilter({
    this.query = '',
    this.category,
    this.when = When.any,
    this.maxDistance,
    this.onlyFree = false,
    this.onlyOpen = false,
    this.sort = EventSort.soonest,
  });

  final String query;
  final Category? category;
  final When when;

  /// Kilometres from home; null for the whole city.
  final double? maxDistance;
  final bool onlyFree;

  /// Hides events without a seat.
  final bool onlyOpen;
  final EventSort sort;

  /// Conditions chosen in the filter sheet.
  int get activeCount => [
    when != When.any,
    maxDistance != null,
    onlyFree,
    onlyOpen,
  ].where((on) => on).length;

  EventFilter copyWith({
    String? query,
    Category? Function()? category,
    When? when,
    double? Function()? maxDistance,
    bool? onlyFree,
    bool? onlyOpen,
    EventSort? sort,
  }) => EventFilter(
    query: query ?? this.query,
    category: category == null ? this.category : category(),
    when: when ?? this.when,
    maxDistance: maxDistance == null ? this.maxDistance : maxDistance(),
    onlyFree: onlyFree ?? this.onlyFree,
    onlyOpen: onlyOpen ?? this.onlyOpen,
    sort: sort ?? this.sort,
  );

  @override
  List<Object?> get props => [
    query,
    category,
    when,
    maxDistance,
    onlyFree,
    onlyOpen,
    sort,
  ];
}

/// Bookable events matching [filter]. Cancelled, started and hidden ones are
/// left out.
List<Meetup> discover(
  Iterable<Meetup> events,
  EventFilter filter, {
  required DateTime now,
  required Area home,
  required bool Function(Meetup event) isHidden,
}) {
  final words = filter.query.toLowerCase().split(RegExp(r'\s+'));
  bool matches(Meetup e) {
    final text =
        '${e.title} ${e.place.name} ${e.place.address} ${e.category.label}'
            .toLowerCase();
    final distance = filter.maxDistance;
    return !e.isCancelled &&
        e.startsAt.isAfter(now) &&
        !isHidden(e) &&
        words.every(text.contains) &&
        (filter.category == null || e.category == filter.category) &&
        filter.when.contains(e.startsAt, now) &&
        (distance == null || e.place.distanceTo(home) <= distance) &&
        (!filter.onlyFree || e.priceCents == 0) &&
        (!filter.onlyOpen || !e.isFull);
  }

  return events.where(matches).toList()..sort((a, b) {
    final order = switch (filter.sort) {
      EventSort.soonest => 0,
      EventSort.nearest =>
        a.place.distanceTo(home).compareTo(b.place.distanceTo(home)),
      EventSort.popular => b.seatsTaken.compareTo(a.seatsTaken),
    };
    return order != 0 ? order : a.startsAt.compareTo(b.startsAt);
  });
}
