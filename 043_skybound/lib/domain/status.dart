import 'package:skybound/core/core.dart';

import 'flight.dart';

enum FlightPhase { scheduled, boarding, gateClosed, airborne, landed }

/// Simulated live status of a flight on one date, stable for the same input.
class FlightStatus extends Equatable {
  const FlightStatus({
    required this.phase,
    required this.delay,
    required this.gate,
    required this.terminal,
    required this.progress,
    required this.departure,
    required this.arrival,
  });

  factory FlightStatus.of(Flight flight, DateTime date, DateTime now) {
    final hash = '${flight.id}${date.year}${date.month}${date.day}'.codeUnits
        .fold(11, (h, c) => (h * 33 + c) % 99991);
    final delay = switch (hash % 10) {
      0 => 55,
      1 || 2 => 20,
      _ => 0,
    };
    final departure = flight.departureAt(date).add(Duration(minutes: delay));
    final arrival = flight.arrivalAt(date).add(Duration(minutes: delay));
    final toGo = departure.difference(now).inMinutes;
    final phase = !now.isBefore(arrival)
        ? FlightPhase.landed
        : !now.isBefore(departure)
        ? FlightPhase.airborne
        : toGo < 15
        ? FlightPhase.gateClosed
        : toGo <= 45
        ? FlightPhase.boarding
        : FlightPhase.scheduled;
    return FlightStatus(
      phase: phase,
      delay: delay,
      gate: '${String.fromCharCode(65 + hash % 5)}${1 + hash ~/ 7 % 28}',
      terminal: '${1 + hash ~/ 11 % 3}',
      progress: switch (phase) {
        FlightPhase.landed => 1,
        FlightPhase.airborne =>
          now.difference(departure).inSeconds /
              arrival.difference(departure).inSeconds,
        _ => 0,
      },
      departure: departure,
      arrival: arrival,
    );
  }

  final FlightPhase phase;

  /// Minutes behind schedule.
  final int delay;
  final String gate;
  final String terminal;

  /// 0 at the gate, 1 after landing.
  final double progress;

  /// Expected times in UTC, delay included.
  final DateTime departure;
  final DateTime arrival;

  String get label => switch (phase) {
    FlightPhase.scheduled => delay == 0 ? 'On time' : 'Delayed $delay min',
    FlightPhase.boarding => 'Boarding',
    FlightPhase.gateClosed => 'Gate closed',
    FlightPhase.airborne => 'In the air',
    FlightPhase.landed => 'Landed',
  };

  @override
  List<Object?> get props => [phase, delay, gate, terminal, progress];
}
