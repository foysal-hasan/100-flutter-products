import 'package:skybound/core/core.dart';

import 'airport.dart';

/// A flight that operates every day.
class Flight extends Entity {
  const Flight({
    required this.id,
    required this.airline,
    required this.number,
    required this.from,
    required this.to,
    required this.departs,
    required this.duration,
    required this.stops,
    required this.price,
    this.via = '',
    this.aircraft = '',
  });

  @override
  final String id;
  final String airline;
  final String number;
  final String from;
  final String to;

  /// Minutes after midnight at the departure airport.
  final int departs;

  /// Minutes from gate to gate, including stops.
  final int duration;
  final int stops;

  /// Reference economy price per adult in US dollars.
  final double price;

  /// Connecting airport, empty when nonstop.
  final String via;
  final String aircraft;

  Airport get origin => Airport.of(from);
  Airport get destination => Airport.of(to);

  /// Local arrival in minutes after midnight of the departure date. May be
  /// negative or beyond 1440 when the date changes on the way.
  int get arrives =>
      departs + duration + destination.utcOffset - origin.utcOffset;

  /// Calendar days between departure and arrival, as printed on tickets.
  int get dayShift => (arrives / 1440).floor();

  DateTime departureAt(DateTime date) => DateTime.utc(
    date.year,
    date.month,
    date.day,
    0,
    departs,
  ).subtract(Duration(minutes: origin.utcOffset));

  DateTime arrivalAt(DateTime date) =>
      departureAt(date).add(Duration(minutes: duration));

  @override
  List<Object?> get props => [
    id, airline, number, from, to, departs, duration, stops, price, via, //
    aircraft,
  ];
}

enum FlightSort { cheapest, fastest, earliest }

class FlightFilter extends Equatable {
  const FlightFilter({
    this.nonstopOnly = false,
    this.airlines = const {},
    this.departAfter = 0,
    this.departBefore = 1440,
    this.maxDuration,
  });

  final bool nonstopOnly;

  /// Empty means every airline.
  final Set<String> airlines;

  /// Departure window in minutes after midnight.
  final int departAfter;
  final int departBefore;
  final int? maxDuration;

  int get activeCount =>
      (nonstopOnly ? 1 : 0) +
      (airlines.isEmpty ? 0 : 1) +
      (departAfter > 0 || departBefore < 1440 ? 1 : 0) +
      (maxDuration == null ? 0 : 1);

  bool matches(Flight f) =>
      (!nonstopOnly || f.stops == 0) &&
      (airlines.isEmpty || airlines.contains(f.airline)) &&
      f.departs >= departAfter &&
      f.departs <= departBefore &&
      (maxDuration == null || f.duration <= maxDuration!);

  FlightFilter copyWith({
    bool? nonstopOnly,
    Set<String>? airlines,
    int? departAfter,
    int? departBefore,
  }) => FlightFilter(
    nonstopOnly: nonstopOnly ?? this.nonstopOnly,
    airlines: airlines ?? this.airlines,
    departAfter: departAfter ?? this.departAfter,
    departBefore: departBefore ?? this.departBefore,
    maxDuration: maxDuration,
  );

  @override
  List<Object?> get props => [
    nonstopOnly,
    airlines,
    departAfter,
    departBefore,
    maxDuration,
  ];
}

/// Flights on a route in the order of [sort]. [priceOf] defaults to the
/// reference price; pass a dated fare to sort by what is actually charged.
List<Flight> findFlights(
  List<Flight> all, {
  required String from,
  required String to,
  FlightSort sort = FlightSort.cheapest,
  FlightFilter filter = const FlightFilter(),
  num Function(Flight flight)? priceOf,
}) {
  final price = priceOf ?? (Flight f) => f.price;
  return all
      .where((f) => f.from == from && f.to == to && filter.matches(f))
      .toList()
    ..sort(
      (a, b) => switch (sort) {
        FlightSort.cheapest => price(a).compareTo(price(b)),
        FlightSort.fastest => a.duration.compareTo(b.duration),
        FlightSort.earliest => a.departs.compareTo(b.departs),
      },
    );
}
