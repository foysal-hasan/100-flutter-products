import 'package:tablevine/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/dining_event.dart';
import '../../domain/venue.dart';
import '../formatting.dart';
import '../pages/event_page.dart';
import 'venue_art.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.venue,
    this.large = false,
  });

  final DiningEvent event;
  final Venue venue;

  /// Adds the picture and summary.
  final bool large;

  @override
  Widget build(BuildContext context) {
    final left = event.seatsLeft(
      context.watch<CollectionCubit<Booking>>().items,
    );
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.lg),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(EventPage(id: event.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (large)
              SizedBox(
                height: 150,
                width: double.infinity,
                child: VenueArt(venue, radius: 0),
              ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          large
                              ? '${Fmt.weekday(event.at)}, ${venue.name}'
                              : dateTimeLabel(event.at),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.primary,
                          ),
                        ),
                      ),
                      Text(usd(event.price), style: context.text.titleMedium),
                    ],
                  ),
                  Text(event.title, style: context.text.headlineSmall),
                  if (large) Text(event.summary, style: muted),
                  const SizedBox(height: 4),
                  Text(
                    left == 0
                        ? 'Sold out'
                        : left <= 5
                        ? 'Only ${countLabel(left, 'seat')} left'
                        : '$left seats left',
                    style: context.text.titleSmall?.copyWith(
                      color: left == 0
                          ? context.colors.onSurfaceVariant
                          : left <= 5
                          ? context.colors.error
                          : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
