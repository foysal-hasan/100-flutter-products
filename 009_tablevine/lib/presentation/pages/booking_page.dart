import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/guest.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../actions.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/booking_terms.dart';
import '../widgets/guest_picker.dart';
import '../widgets/option_row.dart';
import '../widgets/venue_art.dart';
import 'event_page.dart';
import 'reserve_page.dart';
import 'venue_page.dart';
import 'visit_page.dart';

class BookingPage extends StatelessWidget {
  const BookingPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final booking = context.select((CollectionCubit<Booking> c) => c.byId(id));
    if (booking == null) return Scaffold(appBar: AppBar());
    final now = Clock.now();
    final venue = context.select(
      (CollectionCubit<Venue> c) => c.byId(booking.venueId),
    );
    final visit = context
        .watch<CollectionCubit<Visit>>()
        .items
        .where((v) => v.bookingId == id)
        .firstOrNull;
    final guests = context
        .watch<CollectionCubit<Guest>>()
        .items
        .where((g) => booking.guestIds.contains(g.id))
        .toList();
    final needs = tableNeeds(
      guests,
      context.select((PreferencesCubit c) => c.state.needs),
    );
    final upcoming = booking.isUpcoming(now);
    return Scaffold(
      appBar: AppBar(title: Text('Booking ${booking.reference}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          if (venue != null)
            SizedBox(
              height: 170,
              child: Opacity(
                opacity: booking.isCancelled ? 0.45 : 1,
                child: VenueArt(venue),
              ),
            ),
          const SizedBox(height: 18),
          Text(
            booking.eventTitle ?? booking.venueName,
            style: context.text.headlineMedium,
          ),
          const SizedBox(height: Gap.xs),
          Text(
            booking.isCancelled
                ? 'Cancelled ${dateTimeLabel(booking.cancelledAt!)}'
                : upcoming
                ? [
                    dateTimeLabel(booking.at),
                    if (booking.at.difference(now).inDays > 1)
                      untilLabel(booking.at),
                  ].join(', ')
                : '${Fmt.date(booking.at)} at ${Fmt.time(booking.at)}',
            style: context.text.bodyLarge?.copyWith(
              color: booking.isCancelled
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (upcoming)
            Row(
              spacing: Gap.md,
              children: [
                if (booking.canChangeAt(now) && venue != null)
                  Expanded(
                    child: FilledButton(
                      onPressed: () => context.push<void>(
                        ReservePage(venue: venue, existing: booking),
                      ),
                      child: const Text('Change'),
                    ),
                  ),
                if (booking.canCancelAt(now))
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.cancelBooking(booking),
                      child: const Text('Cancel'),
                    ),
                  ),
              ],
            )
          else if (booking.isPast(now))
            FilledButton(
              onPressed: () => context.push<void>(
                visit == null
                    ? VisitPage(booking: booking)
                    : VisitPage(existing: visit),
              ),
              child: Text(
                visit == null ? 'Write in your diary' : 'Open diary entry',
              ),
            )
          else if (venue != null)
            FilledButton(
              onPressed: () => context.push<void>(ReservePage(venue: venue)),
              child: const Text('Book again'),
            ),
          const SizedBox(height: Gap.lg),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.people_outline_rounded,
                title: 'Table for ${booking.party}',
                subtitle: '${booking.area}, until ${Fmt.time(booking.endsAt)}',
              ),
              if (booking.occasion != Occasion.none)
                OptionRow(
                  icon: Icons.celebration_outlined,
                  title: booking.occasion.label,
                ),
              if (booking.note.isNotEmpty)
                OptionRow(
                  icon: Icons.sticky_note_2_outlined,
                  title: 'Your note',
                  subtitle: booking.note,
                ),
              if (booking.prepaid > 0)
                OptionRow(
                  icon: Icons.confirmation_number_outlined,
                  title: '${usd(booking.prepaid)} paid',
                  subtitle: countLabel(booking.party, 'ticket'),
                  onTap: () =>
                      context.push<void>(EventPage(id: booking.eventId!)),
                ),
              if (booking.fee > 0)
                OptionRow(
                  icon: Icons.receipt_long_outlined,
                  title: '${usd(booking.fee)} cancellation fee',
                  subtitle: 'Cancelled after the free period',
                ),
              if (venue != null)
                OptionRow(
                  icon: Icons.storefront_outlined,
                  title: venue.name,
                  subtitle: '${venue.cuisine}, ${venue.area}',
                  onTap: () => context.push<void>(VenuePage(id: venue.id)),
                ),
            ],
          ),
          if (guests.isNotEmpty) ...[
            const SectionHeader('With'),
            GuestStrip(guests: guests),
          ],
          if (upcoming && needs.isNotEmpty) ...[
            const SizedBox(height: Gap.lg),
            NeedsBanner(needs: needs),
          ],
          if (upcoming && !booking.isEvent) ...[
            const SizedBox(height: Gap.xl),
            BookingTerms(
              party: booking.party,
              at: booking.at,
              depositPerGuest: booking.depositPerGuest,
              freeCancelHours: booking.freeCancelHours,
            ),
          ],
        ],
      ),
    );
  }
}
