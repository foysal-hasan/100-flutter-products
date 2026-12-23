import 'package:wanderly/core/core.dart';

import '../../domain/trip.dart';
import '../travel_context.dart';
import 'scene.dart';

class NextTripCard extends StatelessWidget {
  const NextTripCard({super.key, required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final wait = trip.daysUntil(now);
    final white = context.text.bodyMedium?.copyWith(color: Colors.white);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          height: 310,
          child: Scene(
            color: Color(trip.color),
            style: trip.style,
            seed: trip.title.length,
            radius: 30,
            child: SceneShade(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Countdown(
                    wait > 0
                        ? wait == 1
                              ? 'Tomorrow'
                              : 'In $wait days'
                        : 'Day ${trip.dayOf(now)! + 1} of ${trip.days}',
                  ),
                  const Spacer(),
                  Text(
                    trip.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${trip.place}, ${Fmt.dayMonth(trip.start)} to '
                    '${Fmt.dayMonth(trip.end)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: white,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      TravellerStack(trip),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [
                            Text(
                              '${trip.packedCount} of ${trip.packing.length} '
                              'packed',
                              style: context.text.labelMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            LinearProgressIndicator(
                              value: trip.packedRatio,
                              minHeight: 6,
                              color: Colors.white,
                              backgroundColor: Colors.white30,
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Countdown extends StatelessWidget {
  const _Countdown(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      label,
      style: context.text.labelLarge?.copyWith(color: const Color(0xFF14151A)),
    ),
  );
}

/// Overlapping avatars of everyone on the trip.
class TravellerStack extends StatelessWidget {
  const TravellerStack(this.trip, {super.key, this.size = 32});

  final Trip trip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final user = context.select((AccountCubit c) => c.state.user?.name ?? 'Me');
    final names = [user, for (final c in trip.companions) c.name];
    final shown = names.take(4).toList();
    return SizedBox(
      width: size + (shown.length - 1) * size * 0.68,
      height: size,
      child: Stack(
        children: [
          for (final (i, name) in shown.indexed)
            Positioned(
              left: i * size * 0.68,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Avatar(name, size: size - 3),
              ),
            ),
        ],
      ),
    );
  }
}

class TripRow extends StatelessWidget {
  const TripRow({super.key, required this.trip, required this.onTap});

  final Trip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    final now = DateTime.now();
    final spent = context.watchLedger(trip).totalCents;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        padding: const EdgeInsets.all(10),
        onTap: onTap,
        child: Row(
          children: [
            SizedBox.square(
              dimension: 76,
              child: Scene(
                color: Color(trip.color),
                style: trip.style,
                seed: trip.title.length,
                radius: 16,
                child: const SizedBox.expand(),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    trip.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium,
                  ),
                  Text(
                    '${Fmt.date(trip.start)}, ${trip.days} days',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    trip.isPast(now)
                        ? 'Spent ${cents(spent, trip.currency, exact: false)}'
                        : 'In ${trip.daysUntil(now)} days',
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
