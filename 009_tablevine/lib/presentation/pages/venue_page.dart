import 'package:tablevine/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/booking.dart';
import '../../domain/clock.dart';
import '../../domain/dining_event.dart';
import '../../domain/venue.dart';
import '../../domain/visit.dart';
import '../actions.dart';
import '../cubits/search_cubit.dart';
import '../formatting.dart';
import '../widgets/event_card.dart';
import '../widgets/note_sheet.dart';
import '../widgets/option_row.dart';
import '../widgets/venue_art.dart';
import '../widgets/venue_sections.dart';
import 'reserve_page.dart';

class VenuePage extends StatelessWidget {
  const VenuePage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final venue = context.select((CollectionCubit<Venue> c) => c.byId(id));
    if (venue == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'This restaurant is no longer listed',
        ),
      );
    }
    final now = Clock.now();
    final search = context.watch<SearchCubit>().state;
    final slots = availableSlots(
      venue: venue,
      day: search.day,
      party: search.party,
      now: now,
      bookings: context.watch<CollectionCubit<Booking>>().items,
    );
    final events = context.watch<CollectionCubit<DiningEvent>>().items.where(
      (e) => e.venueId == id && e.at.isAfter(now),
    );
    final visits =
        context
            .watch<CollectionCubit<Visit>>()
            .items
            .where((v) => v.venueId == id)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: venue.isSaved ? 'Remove from saved' : 'Save',
            color: context.colors.primary,
            onPressed: () => context.toggleSaved(venue),
            icon: Icon(
              venue.isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: () => context.push<void>(ReservePage(venue: venue)),
          child: Text(
            slots.isEmpty
                ? 'Find another date'
                : 'Reserve, tables from ${Fmt.time(slots.first.time)}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SizedBox(height: 240, child: VenueArt(venue)),
          const SizedBox(height: 18),
          Text(venue.name, style: context.text.displaySmall),
          const SizedBox(height: Gap.xs),
          Text(
            '${venue.cuisine}, ${venue.area}  ·  '
            '${priceLabel(venue.priceLevel)}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Row(
            spacing: Gap.sm,
            children: [
              RatingStars(venue.rating, size: 18),
              Text(
                '${venue.rating} from ${Fmt.number(venue.reviewCount)} guests',
                style: context.text.bodyMedium,
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(
            venue.about,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          const SizedBox(height: Gap.xl),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.restaurant_menu_rounded,
                title: 'Chef ${venue.chef}',
                subtitle: 'Dress code: ${venue.dressCode.toLowerCase()}',
              ),
              OptionRow(
                icon: Icons.schedule_rounded,
                title: closedLabel(venue.closedWeekdays),
                subtitle: venue.servesLunch
                    ? 'Lunch 12:00 to 14:00, dinner 17:30 to 21:30'
                    : 'Dinner 17:30 to 21:30',
              ),
              OptionRow(
                icon: Icons.table_restaurant_rounded,
                title: venue.seating.map((a) => a.name).join(', '),
                subtitle: 'Tables for up to ${venue.maxParty}',
              ),
              OptionRow(
                icon: Icons.event_busy_rounded,
                title: venue.depositPerGuest == 0
                    ? 'No cancellation fee'
                    : '${usd(venue.depositPerGuest)} per guest if you cancel '
                          'late',
                subtitle: venue.freeCancelHours == 0
                    ? 'Just let them know'
                    : 'Free until ${venue.freeCancelHours} hours before',
              ),
              OptionRow(
                icon: Icons.sticky_note_2_outlined,
                title: venue.privateNote.isEmpty
                    ? 'Add a private note'
                    : venue.privateNote,
                subtitle: venue.privateNote.isEmpty
                    ? 'Only you can see it'
                    : 'Your private note',
                onTap: () =>
                    context.sheet<void>((_) => NoteSheet(venue: venue)),
              ),
            ],
          ),
          MenuSection(menu: venue.menu),
          if (events.isNotEmpty) ...[
            const SectionHeader('Special evenings'),
            for (final e in events) EventCard(event: e, venue: venue),
          ],
          if (visits.isNotEmpty) ...[
            const SectionHeader('Your visits'),
            for (final v in visits) VisitLine(visit: v),
          ],
          const SectionHeader('What guests say'),
          for (final r in venue.reviews) ReviewQuote(review: r),
        ],
      ),
    );
  }
}
