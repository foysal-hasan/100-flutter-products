import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/venue.dart';
import '../actions.dart';
import '../cubits/search_cubit.dart';
import '../formatting.dart';
import '../pages/alert_sheet.dart';
import '../pages/confirm_page.dart';
import '../pages/venue_page.dart';
import 'slot_chips.dart';
import 'venue_art.dart';

/// Editorial card with the closest free times for the current search.
class VenueCard extends StatelessWidget {
  const VenueCard(this.venue, {super.key});

  final Venue venue;

  @override
  Widget build(BuildContext context) {
    final search = context.watch<SearchCubit>().state;
    final slots = closestSlots(
      availableSlots(
        venue: venue,
        day: search.day,
        party: search.party,
        now: Clock.now(),
        bookings: context.watch<CollectionCubit<Booking>>().items,
      ),
      search.target,
    );
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 34),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => context.push<void>(VenuePage(id: venue.id)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 206,
                  width: double.infinity,
                  child: VenueArt(
                    venue,
                    child: Align(
                      alignment: Alignment.topRight,
                      child: SaveButton(venue),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        venue.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.headlineSmall,
                      ),
                    ),
                    const Icon(
                      Icons.star_rounded,
                      size: 18,
                      color: Color(0xFFB8925A),
                    ),
                    const SizedBox(width: 3),
                    Text('${venue.rating}', style: context.text.titleSmall),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${venue.cuisine}, ${venue.area}  ·  '
                  '${priceLabel(venue.priceLevel)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          if (slots.isNotEmpty)
            SlotChips(
              slots: slots,
              onSelected: (slot) => context.push<void>(
                ConfirmPage(venue: venue, slot: slot, party: search.party),
              ),
            )
          else
            _NoTable(venue: venue, search: search),
        ],
      ),
    );
  }
}

class _NoTable extends StatelessWidget {
  const _NoTable({required this.venue, required this.search});

  final Venue venue;
  final TableSearch search;

  @override
  Widget build(BuildContext context) {
    final tooBig = search.party > venue.maxParty;
    final closed = !venue.isOpenOn(search.day);
    return Row(
      children: [
        Expanded(
          child: Text(
            tooBig
                ? 'Seats up to ${venue.maxParty} at one table'
                : closed
                ? 'Closed on ${Fmt.pattern('EEEE', search.day)}s'
                : 'Fully booked ${dayLabel(search.day).toLowerCase()}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
        if (!tooBig && !closed)
          TextButton.icon(
            onPressed: () => showAlertSheet(
              context,
              venue: venue,
              day: search.day,
              party: search.party,
            ),
            icon: const Icon(Icons.notifications_none_rounded, size: 18),
            label: const Text('Notify me'),
          ),
      ],
    );
  }
}

class SaveButton extends StatelessWidget {
  const SaveButton(this.venue, {super.key});

  final Venue venue;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: venue.isSaved ? 'Remove from saved' : 'Save ${venue.name}',
    color: Colors.white,
    onPressed: () => context.toggleSaved(venue),
    icon: Icon(
      venue.isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
      shadows: const [Shadow(blurRadius: 8, color: Colors.black54)],
    ),
  );
}
