import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/dining_event.dart';
import '../../domain/venue.dart';
import '../actions.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/venue_art.dart';
import 'success_page.dart';
import 'venue_page.dart';

class EventPage extends StatefulWidget {
  const EventPage({super.key, required this.id});

  final String id;

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  int _tickets = 2;
  bool _saving = false;

  Future<void> _buy(DiningEvent event, Venue venue, int tickets) async {
    final cubit = context.read<CollectionCubit<Booking>>();
    final navigator = Navigator.of(context);
    final total = event.price * tickets;
    final confirmed = await context.confirm(
      title: 'Buy ${countLabel(tickets, 'ticket')}?',
      message: '${usd(total)} is charged now. Demo mode: no money moves.',
      action: 'Pay ${usd(total)}',
    );
    if (!confirmed || !mounted) return;
    if (event.seatsLeft(cubit.items) < tickets) {
      context.toast('Those seats were just taken');
      return;
    }
    final booking = Booking(
      id: newId(),
      reference: nextReference(cubit.items),
      venueId: venue.id,
      venueName: venue.name,
      at: event.at,
      minutes: event.minutes,
      party: tickets,
      area: 'Event seating',
      createdAt: Clock.now(),
      freeCancelHours: DiningEvent.freeCancelHours,
      eventId: event.id,
      eventTitle: event.title,
      prepaid: total,
    );
    setState(() => _saving = true);
    final saved = await cubit.add(booking);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => SuccessPage(bookingId: booking.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final event = context.select(
      (CollectionCubit<DiningEvent> c) => c.byId(widget.id),
    );
    final venue = event == null
        ? null
        : context.select((CollectionCubit<Venue> c) => c.byId(event.venueId));
    if (event == null || venue == null) return Scaffold(appBar: AppBar());
    final bookings = context.watch<CollectionCubit<Booking>>().items;
    final max = event.maxFor(bookings);
    final tickets = _tickets.clamp(max == 0 ? 0 : 1, max);
    final over = !event.at.isAfter(Clock.now());
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            if (max > 0 && !over)
              QuantityStepper(
                value: tickets,
                max: max,
                onChanged: (v) => setState(() => _tickets = v),
              ),
            Expanded(
              child: FilledButton(
                onPressed: max == 0 || over || _saving
                    ? null
                    : () => _buy(event, venue, tickets),
                child: Text(
                  over
                      ? 'This evening has passed'
                      : max == 0
                      ? 'Sold out'
                      : 'Book ${usd(event.price * tickets)}',
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(height: 220, child: VenueArt(venue)),
          const SizedBox(height: 18),
          Text(event.title, style: context.text.displaySmall),
          const SizedBox(height: Gap.sm),
          Text(
            event.summary,
            style: context.text.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: Gap.xl),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.calendar_today_rounded,
                title: dateTimeLabel(event.at),
                subtitle:
                    'About ${(event.minutes / 60).toStringAsFixed(1).replaceFirst('.0', '')} hours',
              ),
              OptionRow(
                icon: Icons.storefront_outlined,
                title: venue.name,
                subtitle: '${venue.cuisine}, ${venue.area}',
                onTap: () => context.push<void>(VenuePage(id: venue.id)),
              ),
              OptionRow(
                icon: Icons.event_seat_outlined,
                title:
                    '${event.seatsLeft(bookings)} of ${event.capacity} seats '
                    'left',
                subtitle: '${usd(event.price)} per person, drinks extra',
              ),
              const OptionRow(
                icon: Icons.event_busy_rounded,
                title: 'Refunds',
                subtitle:
                    'In full until ${DiningEvent.freeCancelHours} hours '
                    'before, half after that',
              ),
            ],
          ),
          const SectionHeader('The evening'),
          for (final (i, part) in event.programme.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Gap.lg,
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${i + 1}',
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.tertiary,
                      ),
                    ),
                  ),
                  Expanded(child: Text(part, style: context.text.bodyLarge)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
