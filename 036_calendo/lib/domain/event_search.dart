import 'package:calendo/core/core.dart' show Equatable;

import 'event.dart';

enum SearchPeriod {
  upcoming('Upcoming'),
  past('Past'),
  all('Any time');

  const SearchPeriod(this.label);

  final String label;
}

/// Filters of the search page.
class EventQuery extends Equatable {
  const EventQuery({
    this.text = '',
    this.period = SearchPeriod.upcoming,
    this.calendarIds = const {},
    this.withGuestsOnly = false,
    this.newestFirst = false,
  });

  final String text;
  final SearchPeriod period;

  /// Empty means every calendar.
  final Set<String> calendarIds;
  final bool withGuestsOnly;
  final bool newestFirst;

  bool get isFiltered =>
      calendarIds.isNotEmpty ||
      withGuestsOnly ||
      period != SearchPeriod.upcoming;

  EventQuery copyWith({
    String? text,
    SearchPeriod? period,
    Set<String>? calendarIds,
    bool? withGuestsOnly,
    bool? newestFirst,
  }) => EventQuery(
    text: text ?? this.text,
    period: period ?? this.period,
    calendarIds: calendarIds ?? this.calendarIds,
    withGuestsOnly: withGuestsOnly ?? this.withGuestsOnly,
    newestFirst: newestFirst ?? this.newestFirst,
  );

  /// Every word must appear in the title, place, notes or a guest's name. A
  /// repeating event is listed once, at the occurrence nearest to [now].
  List<CalendarEvent> apply(
    List<CalendarEvent> occurrences, {
    required DateTime now,
    Map<String, String> guestNames = const {},
  }) {
    final words = text.toLowerCase().split(' ').where((w) => w.isNotEmpty);
    bool matches(CalendarEvent e) {
      if (period == SearchPeriod.upcoming && !e.end.isAfter(now)) return false;
      if (period == SearchPeriod.past && e.end.isAfter(now)) return false;
      if (calendarIds.isNotEmpty && !calendarIds.contains(e.calendarId)) {
        return false;
      }
      if (withGuestsOnly && e.guests.isEmpty && !e.isInvitation) return false;
      final haystack = [
        e.title,
        e.location,
        e.notes,
        for (final id in [...e.guests.keys, e.organizerId])
          guestNames[id] ?? '',
      ].join(' ').toLowerCase();
      return words.every(haystack.contains);
    }

    final nearest = <String, CalendarEvent>{};
    for (final e in occurrences.where(matches)) {
      final other = nearest[e.id];
      if (other == null ||
          e.start.difference(now).abs() < other.start.difference(now).abs()) {
        nearest[e.id] = e;
      }
    }
    final found = nearest.values.toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return newestFirst ? found.reversed.toList() : found;
  }

  @override
  List<Object?> get props => [
    text,
    period,
    calendarIds,
    withGuestsOnly,
    newestFirst,
  ];
}
