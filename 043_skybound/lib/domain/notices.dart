import 'package:skybound/core/core.dart';

import 'booking.dart';
import 'fares.dart';
import 'flight.dart';
import 'status.dart';
import 'traveller.dart';

enum NoticeKind { checkIn, delay, fare, passport, upcoming }

class Notice extends Equatable {
  const Notice({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    this.bookingId,
    this.travellerId,
  });

  final String id;
  final NoticeKind kind;
  final String title;
  final String body;
  final String? bookingId;
  final String? travellerId;

  @override
  List<Object?> get props => [id, kind, title, body, bookingId, travellerId];
}

/// Everything the traveller should act on, most urgent kind first.
List<Notice> noticesFor({
  required List<Booking> bookings,
  required List<Flight> flights,
  required List<FareWatch> watches,
  required List<Traveller> travellers,
  required DateTime now,
}) {
  final byId = {for (final f in flights) f.id: f};
  final notices = <Notice>[];
  for (final b in bookings.where((b) => !b.isCancelled)) {
    for (final (i, leg) in b.legs.indexed) {
      final flight = byId[leg.flightId];
      if (flight == null || !flight.departureAt(leg.date).isAfter(now)) {
        continue;
      }
      final route = '${flight.origin.city} to ${flight.destination.city}';
      final hours = flight.departureAt(leg.date).difference(now).inHours;
      if (b.checkIn(i, flight, now) == CheckInState.open) {
        notices.add(
          Notice(
            id: 'checkin-${b.id}-$i',
            kind: NoticeKind.checkIn,
            title: 'Check-in is open',
            body: '$route, ${flight.number}. Get your boarding pass now.',
            bookingId: b.id,
          ),
        );
      }
      final status = FlightStatus.of(flight, leg.date, now);
      if (hours < 24 && status.delay > 0) {
        notices.add(
          Notice(
            id: 'delay-${b.id}-$i-${status.delay}',
            kind: NoticeKind.delay,
            title: '${flight.number} is delayed',
            body: '$route now leaves ${status.delay} minutes later.',
            bookingId: b.id,
          ),
        );
      }
      if (i == 0 && hours >= 36 && hours <= 24 * 30) {
        notices.add(
          Notice(
            id: 'upcoming-${b.id}',
            kind: NoticeKind.upcoming,
            title:
                '${flight.destination.city} in '
                '${leg.date.difference(now.dateOnly).inDays} days',
            body: '${flight.number} on ${Fmt.weekday(leg.date)}.',
            bookingId: b.id,
          ),
        );
      }
    }
    final goal = byId[b.legs.first.flightId]?.destination.city;
    if (goal == null || b.isPast((id) => byId[id]!, now)) continue;
    for (final p in b.passengers) {
      final person = travellers.where((t) => t.id == p.travellerId).firstOrNull;
      final problem = person?.documentProblem(b.legs.last.date);
      if (problem == null) continue;
      notices.add(
        Notice(
          id: 'passport-${b.id}-${person!.id}',
          kind: NoticeKind.passport,
          title: '${person.name.split(' ').first}: check the passport',
          body: '$problem. Trip to $goal, ${b.id}.',
          bookingId: b.id,
          travellerId: person.id,
        ),
      );
    }
  }
  for (final w in watches.where((w) => !w.isExpired(now))) {
    final fare = cheapestOn(
      flights,
      from: w.from,
      to: w.to,
      date: w.date,
      today: now,
    );
    if (fare == null || fare > w.target) continue;
    notices.add(
      Notice(
        id: 'fare-${w.id}-$fare',
        kind: NoticeKind.fare,
        title: '${w.from} to ${w.to} dropped to \$$fare',
        body: 'Your target for ${Fmt.dayMonth(w.date)} was \$${w.target}.',
      ),
    );
  }
  return notices..sort((a, b) => a.kind.index.compareTo(b.kind.index));
}
