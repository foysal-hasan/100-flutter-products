import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/flight.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import 'booking_page.dart';

enum _Tab { upcoming, past, cancelled }

class TripsPage extends StatefulWidget {
  const TripsPage({super.key});

  @override
  State<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends State<TripsPage> {
  final _search = TextEditingController();
  _Tab _tab = _Tab.upcoming;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My trips')),
    body: CollectionView<Flight>(
      builder: (context, _) => CollectionView<Booking>(
        empty: EmptyState(
          icon: Icons.airplane_ticket_outlined,
          title: 'No trips yet',
          message: 'Book a flight and it shows up here with its boarding pass.',
          actionLabel: 'Search flights',
          onAction: () => AppShell.goTo(context, 0),
        ),
        builder: (context, bookings) {
          final flights = context.read<FlightCubit>();
          final now = DateTime.now();
          _Tab tabOf(Booking b) => b.isCancelled
              ? _Tab.cancelled
              : b.isPast((id) => flights.byId(id)!, now)
              ? _Tab.past
              : _Tab.upcoming;
          final needle = _search.text.trim().toLowerCase();
          final shown =
              bookings.where((b) {
                final route = [
                  for (final l in b.legs) ...[
                    flights.byId(l.flightId)!.origin.city,
                    flights.byId(l.flightId)!.destination.city,
                  ],
                  b.id,
                ].join(' ').toLowerCase();
                return tabOf(b) == _tab && route.contains(needle);
              }).toList()..sort(
                (a, b) => _tab == _Tab.upcoming
                    ? a.legs.first.date.compareTo(b.legs.first.date)
                    : b.legs.first.date.compareTo(a.legs.first.date),
              );
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              SearchField(
                controller: _search,
                hint: 'City or reference',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              SegmentedButton<_Tab>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: _Tab.upcoming, label: Text('Upcoming')),
                  ButtonSegment(value: _Tab.past, label: Text('Flown')),
                  ButtonSegment(
                    value: _Tab.cancelled,
                    label: Text('Cancelled', maxLines: 1),
                  ),
                ],
                selected: {_tab},
                onSelectionChanged: (v) => setState(() => _tab = v.first),
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.airplane_ticket_outlined,
                  title: needle.isEmpty
                      ? 'Nothing here'
                      : 'No trips match your search',
                  actionLabel: needle.isEmpty ? null : 'Clear search',
                  onAction: () => setState(_search.clear),
                ),
              for (final b in shown) _TripCard(b),
            ],
          );
        },
      ),
    ),
  );
}

class _TripCard extends StatelessWidget {
  const _TripCard(this.booking);

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    final leg = booking.legs.first;
    final flight = context.watchFlight(leg.flightId);
    if (flight == null) return const SizedBox.shrink();
    final now = DateTime.now();
    final isOpen =
        !booking.isCancelled &&
        booking.legs.indexed.any(
          (e) =>
              booking.checkIn(
                e.$1,
                context.read<FlightCubit>().byId(e.$2.flightId)!,
                now,
              ) ==
              CheckInState.open,
        );
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
        child: Column(
          children: [
            Row(
              children: [
                AirlineMark(flight, size: 42),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${flight.origin.city} to ${flight.destination.city}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                      Text(
                        booking.legs.length > 1
                            ? '${Fmt.dayMonth(leg.date)} to '
                                  '${Fmt.date(booking.legs.last.date)}'
                            : Fmt.date(leg.date),
                        style: muted,
                      ),
                    ],
                  ),
                ),
                if (isOpen)
                  const Pill('Check in', color: Color(0xFFD97706))
                else
                  const Icon(Icons.chevron_right_rounded),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                Text(booking.id, style: context.text.titleSmall),
                const Spacer(),
                Text(
                  '${plural(booking.passengers.length, 'traveller')}, '
                  '${booking.cabin.label}',
                  style: muted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
