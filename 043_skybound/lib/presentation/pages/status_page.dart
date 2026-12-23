import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/status.dart';
import '../flyer_context.dart';
import '../widgets/globe.dart';
import '../widgets/rows.dart';
import 'status_search_page.dart';

class StatusPage extends StatelessWidget {
  const StatusPage({super.key, required this.flightId, required this.date});

  final String flightId;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final flight = context.watchFlight(flightId);
    if (flight == null) return const Scaffold();
    final now = DateTime.now();
    final status = FlightStatus.of(flight, date, now);
    final minutesLeft = status.arrival.difference(now).inMinutes;
    String local(DateTime utc, Airport airport) =>
        Fmt.time(utc.add(Duration(minutes: airport.utcOffset)));
    return Scaffold(
      appBar: AppBar(title: Text(flight.number)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: SizedBox(
              height: 270,
              child: RouteGlobe(
                from: flight.origin,
                to: flight.destination,
                progress: status.progress,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${flight.origin.city} to ${flight.destination.city}',
                  style: context.text.headlineSmall,
                ),
              ),
              const SizedBox(width: 10),
              Pill(status.label, color: statusColor(status)),
            ],
          ),
          Text(
            '${flight.airline}, ${Fmt.weekday(date)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (status.phase == FlightPhase.airborne) ...[
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: status.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(9),
            ),
            const SizedBox(height: 6),
            Text('Lands in ${durationOf(minutesLeft)}'),
          ],
          const SizedBox(height: 18),
          Row(
            spacing: 12,
            children: [
              for (final (label, airport, planned, expected) in [
                (
                  'Departure',
                  flight.origin,
                  clockOf(flight.departs),
                  local(status.departure, flight.origin),
                ),
                (
                  'Arrival',
                  flight.destination,
                  '${clockOf(flight.arrives)}${shiftLabel(flight)}',
                  local(status.arrival, flight.destination),
                ),
              ])
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(label, style: context.text.bodySmall),
                        Text(expected, style: context.text.headlineSmall),
                        Text(
                          status.delay > 0 ? 'was $planned' : airport.code,
                          style: context.text.bodyMedium?.copyWith(
                            color: status.delay > 0
                                ? const Color(0xFFDC2626)
                                : context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                ValueRow('Terminal', status.terminal),
                ValueRow('Gate', status.gate),
                ValueRow('Aircraft', flight.aircraft),
                ValueRow(
                  'Route',
                  flight.stops == 0
                      ? 'Nonstop'
                      : 'Via ${Airport.of(flight.via).city}',
                ),
                ValueRow(
                  'Distance',
                  '${Fmt.number(flight.origin.distanceTo(flight.destination).round())} km',
                ),
                ValueRow('Gate to gate', durationOf(flight.duration)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
