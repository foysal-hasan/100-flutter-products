import 'package:packlight/core/core.dart';

import '../../domain/trip.dart';
import '../pack_context.dart';
import '../pages/trip_page.dart';
import 'suitcase.dart';

/// Trip card shaped like a luggage tag, with an x-ray of the main bag.
class LuggageTag extends StatelessWidget {
  const LuggageTag(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final wait = trip.daysUntil(now);
    final heaviest = trip.luggage.isEmpty
        ? null
        : trip.luggage.reduce(
            (a, b) => trip.loadOf(b) > trip.loadOf(a) ? b : a,
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        onTap: () => context.push<void>(TripPage(tripId: trip.id)),
        padding: EdgeInsets.zero,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 60,
                color: context.colors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CircleAvatar(
                      radius: 8,
                      backgroundColor: context.colors.surface,
                    ),
                    Icon(
                      tripIcon(trip.type),
                      color: context.colors.onPrimary,
                      size: 28,
                    ),
                    Column(
                      children: [
                        Text(
                          wait > 0 ? '$wait' : 'Now',
                          style: context.text.titleLarge?.copyWith(
                            color: context.colors.onPrimary,
                          ),
                        ),
                        if (wait > 0)
                          Text(
                            wait == 1 ? 'day' : 'days',
                            style: context.text.labelSmall?.copyWith(
                              color: context.colors.onPrimary,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        trip.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge,
                      ),
                      Text(
                        '${dateRange(trip)}, ${trip.high} °C',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '${trip.packedCount} of ${trip.items.length} packed',
                        style: context.text.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      if (heaviest != null) LoadBar(trip: trip, bag: heaviest),
                    ],
                  ),
                ),
              ),
              if (heaviest != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: SuitcaseXray(trip: trip, bag: heaviest, height: 92),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class PastTripRow extends StatelessWidget {
  const PastTripRow(this.trip, {super.key});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final unused = trip.items.where((i) => i.wasUsed == false).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push<void>(TripPage(tripId: trip.id)),
        child: Row(
          children: [
            Icon(tripIcon(trip.type), color: context.colors.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trip.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    '${Fmt.pattern('MMM y', trip.departs)}, '
                    '${context.unit.large(trip.itemGrams)}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            trip.isReviewed
                ? Text(
                    unused == 0 ? 'All used' : '$unused unused',
                    style: context.text.labelLarge?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  )
                : const Pill('Review', color: Color(0xFFB7791F)),
          ],
        ),
      ),
    );
  }
}
