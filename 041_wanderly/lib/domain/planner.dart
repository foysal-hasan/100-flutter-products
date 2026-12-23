import 'package:wanderly/core/core.dart';

import 'booking.dart';
import 'trip.dart';

/// One line of a day plan: an [activity] or a [booking] that starts that day.
class AgendaEntry extends Equatable {
  const AgendaEntry.activity(Activity this.activity) : booking = null;
  const AgendaEntry.booking(Booking this.booking) : activity = null;

  final Activity? activity;
  final Booking? booking;

  int get minutes =>
      activity?.minutes ?? booking!.start.hour * 60 + booking!.start.minute;

  @override
  List<Object?> get props => [activity, booking];
}

/// Activities and active bookings of [day], in time order.
List<AgendaEntry> agendaOf(Trip trip, List<Booking> bookings, int day) => [
  for (final a in trip.agenda(day)) AgendaEntry.activity(a),
  for (final b in bookings)
    if (!b.cancelled && b.tripId == trip.id && trip.dayOf(b.start) == day)
      AgendaEntry.booking(b),
]..sort((a, b) => a.minutes.compareTo(b.minutes));

/// First start time on [day] with [duration] free minutes, or null when the day
/// is full. Starts are rounded up to a quarter hour. Stays do not block time;
/// other bookings do.
int? nextFreeSlot(
  Trip trip,
  List<Booking> bookings,
  int day, {
  int duration = 60,
  int dayStart = 9 * 60,
  int dayEnd = 22 * 60,
}) {
  final busy = [
    for (final a in trip.agenda(day)) (a.minutes, a.endMinutes),
    for (final b in bookings)
      if (!b.cancelled &&
          b.kind != BookingKind.stay &&
          b.tripId == trip.id &&
          trip.dayOf(b.start) == day)
        (
          b.start.hour * 60 + b.start.minute,
          b.start.hour * 60 +
              b.start.minute +
              b.end.difference(b.start).inMinutes,
        ),
  ]..sort((a, b) => a.$1.compareTo(b.$1));
  var cursor = dayStart;
  for (final (start, end) in busy) {
    if (start - cursor >= duration) break;
    if (end > cursor) cursor = (end / 15).ceil() * 15;
  }
  return cursor + duration <= dayEnd ? cursor : null;
}

/// Plain-text itinerary for sharing.
String shareText(Trip trip, List<Booking> bookings) {
  final lines = [
    trip.title,
    '${trip.place}, ${Fmt.date(trip.start)} to ${Fmt.date(trip.end)}',
  ];
  for (var day = 0; day < trip.days; day++) {
    lines.addAll(['', 'Day ${day + 1}, ${Fmt.weekday(trip.dateOf(day))}']);
    final agenda = agendaOf(trip, bookings, day);
    if (agenda.isEmpty) lines.add('  Free day');
    for (final entry in agenda) {
      final title = entry.activity?.title ?? entry.booking!.title;
      lines.add('  ${clockOf(entry.minutes)}  $title');
    }
  }
  return lines.join('\n');
}

/// `09:30` from minutes after midnight; wraps past midnight.
String clockOf(int minutes) {
  final m = minutes % 1440;
  return '${(m ~/ 60).toString().padLeft(2, '0')}:'
      '${(m % 60).toString().padLeft(2, '0')}';
}

/// `45 min`, `2 h` or `1 h 30`.
String durationLabel(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '$m min';
  return m == 0 ? '$h h' : '$h h $m';
}

/// Items worth packing for the trip that are not on its list yet.
Map<String, List<String>> packingSuggestions(Trip trip) {
  final have = {for (final p in trip.packing) p.name.toLowerCase()};
  final ideas = {
    'Essentials': ['Passport', 'Travel insurance', 'Phone charger'],
    'Clothing': [
      '${(trip.days + 1).clamp(2, 8)} sets of underwear',
      if (trip.style == 'Beach') ...['Swimwear', 'Sun hat', 'Sandals'],
      if (trip.style == 'Mountain') ...['Hiking boots', 'Thermal layer'],
      if (trip.style == 'Nature') ...['Waterproof jacket', 'Warm layer'],
      if (trip.style == 'City') ...['Walking shoes', 'Smart outfit'],
    ],
    'Toiletries': ['Toothbrush', if (trip.style == 'Beach') 'Sunscreen'],
    if (trip.days >= 7) 'Laundry': ['Travel detergent', 'Laundry bag'],
  };
  return {
    for (final MapEntry(:key, :value) in ideas.entries)
      if (value.any((name) => !have.contains(name.toLowerCase())))
        key: value.where((name) => !have.contains(name.toLowerCase())).toList(),
  };
}
