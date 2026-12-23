import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../pages/train_page.dart';
import '../rail_context.dart';
import 'rail_bits.dart';
import 'stops_timeline.dart';

/// Every train of a journey with its stops, and the changes in between.
class JourneyLegs extends StatelessWidget {
  const JourneyLegs({
    super.key,
    required this.journey,
    required this.date,
    this.reservations = const [],
  });

  final Journey journey;
  final DateTime date;

  /// One entry per leg when seats are booked.
  final List<SeatReservation?> reservations;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return Column(
      children: [
        for (final (i, leg) in journey.legs.indexed) ...[
          _LegCard(
            leg: leg,
            live: LiveTrain.of(leg.train, date, now),
            showLive: date.isSameDay(now) || date.isBefore(now),
            date: date,
            reservation: i < reservations.length ? reservations[i] : null,
          ),
          if (i < journey.legs.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  Icon(
                    Icons.directions_walk_rounded,
                    size: 20,
                    color: context.colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${durationOf(journey.transferAfter(i))} to change at '
                      '${context.stationName(leg.to)}',
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}

class _LegCard extends StatelessWidget {
  const _LegCard({
    required this.leg,
    required this.live,
    required this.showLive,
    required this.date,
    this.reservation,
  });

  final JourneyLeg leg;
  final LiveTrain live;
  final bool showLive;
  final DateTime date;
  final SeatReservation? reservation;

  @override
  Widget build(BuildContext context) {
    final color = context.lineColor(leg.train.lineId);
    final first = leg.train.indexOf(leg.from);
    final position = live.position - first;
    final isAboard =
        live.isRunning && position >= 0 && position <= leg.stops.length - 1;
    return AppCard(
      onTap: () =>
          context.push<void>(TrainPage(trainId: leg.train.id, date: date)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  leg.train.id,
                  style: context.text.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  leg.train.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
              ),
              if (showLive) DelayPill(live) else BusyLevel(live.busyness),
            ],
          ),
          const SizedBox(height: 6),
          StopsTimeline(
            stops: leg.stops,
            color: color,
            delay: showLive ? live.delay : 0,
            position: isAboard ? position : null,
          ),
          if (reservation != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Icon(
                    Icons.event_seat_rounded,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      reservation!.label,
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
