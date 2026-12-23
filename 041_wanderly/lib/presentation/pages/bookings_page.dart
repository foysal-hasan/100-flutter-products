import 'package:wanderly/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/trip.dart';
import '../travel_context.dart';
import '../widgets/kinds.dart';
import 'booking_form_page.dart';
import 'booking_page.dart';

/// Reservations wallet, for all trips or only [tripId].
class BookingsPage extends StatefulWidget {
  const BookingsPage({super.key, this.tripId});

  final String? tripId;

  @override
  State<BookingsPage> createState() => _BookingsPageState();
}

class _BookingsPageState extends State<BookingsPage> {
  final _search = TextEditingController();
  BookingPhase _phase = BookingPhase.upcoming;
  BookingKind? _kind;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _kind = null;
  });

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripCubit>();
    final trip = widget.tripId == null ? null : trips.byId(widget.tripId!);
    return Scaffold(
      appBar: AppBar(title: Text(trip == null ? 'Bookings' : trip.title)),
      floatingActionButton: trips.items.isEmpty
          ? null
          : FloatingActionButton.extended(
              heroTag: 'addBooking${widget.tripId}',
              onPressed: () =>
                  context.push<void>(BookingFormPage(tripId: widget.tripId)),
              icon: const Icon(Icons.add),
              label: const Text('Add booking'),
            ),
      body: CollectionView<Booking>(
        builder: (context, all) {
          final own = widget.tripId == null
              ? all
              : all.where((b) => b.tripId == widget.tripId).toList();
          final shown = filterBookings(
            own,
            now: DateTime.now(),
            phase: _phase,
            kind: _kind,
            query: _search.text,
          );
          final isFiltered = _kind != null || _search.text.isNotEmpty;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
            children: [
              SearchField(
                controller: _search,
                hint: 'Name, provider or code',
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<BookingPhase>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: BookingPhase.upcoming,
                      label: Text('Upcoming'),
                    ),
                    ButtonSegment(
                      value: BookingPhase.past,
                      label: Text('Past'),
                    ),
                    ButtonSegment(
                      value: BookingPhase.cancelled,
                      label: Text('Cancelled', maxLines: 1),
                    ),
                  ],
                  selected: {_phase},
                  onSelectionChanged: (v) => setState(() => _phase = v.first),
                ),
              ),
              const SizedBox(height: 10),
              ChoiceChips<BookingKind?>(
                values: const [null, ...BookingKind.values],
                selected: _kind,
                labelOf: (k) => k?.label ?? 'All',
                onSelected: (k) => setState(() => _kind = k),
              ),
              const SizedBox(height: 16),
              if (shown.isEmpty)
                EmptyState(
                  icon: Icons.confirmation_number_outlined,
                  title: isFiltered ? 'No matching bookings' : 'Nothing here',
                  message: isFiltered
                      ? null
                      : 'Keep flights, stays and tables in one place.',
                  actionLabel: isFiltered ? 'Clear filters' : null,
                  onAction: _clear,
                ),
              for (final booking in shown)
                BookingCard(
                  booking: booking,
                  trip: widget.tripId == null
                      ? trips.byId(booking.tripId)
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, this.trip});

  final Booking booking;

  /// Shown under the title when the list spans several trips.
  final Trip? trip;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final currency =
        context.select((TripCubit c) => c.byId(booking.tripId)?.currency) ??
        'USD';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => context.push<void>(BookingPage(bookingId: booking.id)),
        child: Row(
          children: [
            KindBadge(
              icon: booking.kind.icon,
              color: booking.cancelled
                  ? context.colors.onSurfaceVariant
                  : booking.kind.color,
              size: 48,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${Fmt.weekday(booking.start)}, ${Fmt.time(booking.start)}',
                    style: muted,
                  ),
                  if (trip != null)
                    Text(
                      trip!.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 6,
              children: [
                Text(
                  money(booking.cost, currency),
                  style: context.text.titleSmall,
                ),
                BookingStatusPill(booking),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class BookingStatusPill extends StatelessWidget {
  const BookingStatusPill(this.booking, {super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context) => booking.cancelled
      ? Pill('Cancelled', color: context.colors.onSurfaceVariant)
      : booking.paid
      ? const Pill('Paid')
      : const Pill('To pay', color: Color(0xFFEA580C));
}
