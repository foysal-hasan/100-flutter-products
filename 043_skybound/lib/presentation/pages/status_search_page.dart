import 'package:skybound/core/core.dart';

import '../../domain/airport.dart';
import '../../domain/flight.dart';
import '../../domain/status.dart';
import '../cubits/preferences_cubit.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import 'airport_page.dart';
import 'status_page.dart';

/// Departure board of one airport with search.
class StatusSearchPage extends StatefulWidget {
  const StatusSearchPage({super.key});

  @override
  State<StatusSearchPage> createState() => _StatusSearchPageState();
}

class _StatusSearchPageState extends State<StatusSearchPage> {
  final _search = TextEditingController();
  late String _airport = context.read<PreferencesCubit>().state.home;
  int _day = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickAirport() async {
    final code = await context.push<String>(
      const AirportPage(title: 'Departures from'),
    );
    if (code != null && mounted) setState(() => _airport = code);
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + _day);
    final needle = _search.text.trim().toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flight status'),
        actions: [
          TextButton.icon(
            onPressed: _pickAirport,
            icon: const Icon(Icons.place_outlined, size: 20),
            label: Text(Airport.of(_airport).city),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: CollectionView<Flight>(
        builder: (context, all) {
          final shown =
              all
                  .where(
                    (f) =>
                        f.from == _airport &&
                        '${f.number} ${f.airline} ${f.destination.city}'
                            .toLowerCase()
                            .contains(needle),
                  )
                  .toList()
                ..sort((a, b) => a.departs.compareTo(b.departs));
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SearchField(
                controller: _search,
                hint: 'Flight number, airline or city',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              ChoiceChips<int>(
                values: const [-1, 0, 1],
                selected: _day,
                labelOf: (d) => switch (d) {
                  -1 => 'Yesterday',
                  0 => 'Today',
                  _ => 'Tomorrow',
                },
                onSelected: (d) => setState(() => _day = d),
              ),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No flights found',
                  actionLabel: 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              for (final flight in shown) ...[
                _BoardRow(flight: flight, date: date),
                const Divider(),
              ],
            ],
          );
        },
      ),
    );
  }
}

Color statusColor(FlightStatus status) => switch (status.phase) {
  FlightPhase.boarding || FlightPhase.gateClosed => const Color(0xFFD97706),
  FlightPhase.airborne => const Color(0xFF2563EB),
  FlightPhase.landed => const Color(0xFF64748B),
  FlightPhase.scheduled =>
    status.delay > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
};

class _BoardRow extends StatelessWidget {
  const _BoardRow({required this.flight, required this.date});

  final Flight flight;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final status = FlightStatus.of(flight, date, DateTime.now());
    return InkWell(
      onTap: () =>
          context.push<void>(StatusPage(flightId: flight.id, date: date)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 58,
              child: Text(
                clockOf(flight.departs),
                style: context.text.titleMedium,
              ),
            ),
            AirlineMark(flight, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flight.destination.city,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${flight.number}, gate ${status.gate}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Pill(status.label, color: statusColor(status)),
          ],
        ),
      ),
    );
  }
}
