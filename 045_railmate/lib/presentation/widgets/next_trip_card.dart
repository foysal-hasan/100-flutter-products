import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../pages/ticket_page.dart';
import '../rail_context.dart';
import 'rail_bits.dart';

/// The soonest ticket that is still ahead or under way.
class NextTripCard extends StatelessWidget {
  const NextTripCard({super.key});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    (RailTicket, Journey)? next;
    for (final ticket in context.watch<TicketCubit>().items) {
      final journey = context.journeyOf(ticket);
      if (journey == null || ticket.isRefunded) continue;
      if (ticket.arrivalOf(journey).isBefore(now)) continue;
      if (next == null ||
          ticket.departureOf(journey).isBefore(next.$1.departureOf(next.$2))) {
        next = (ticket, journey);
      }
    }
    if (next == null) return const SizedBox.shrink();
    final (ticket, journey) = next;
    final live = LiveTrain.of(journey.legs.first.train, ticket.date, now);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AppCard(
        onTap: () => context.push<void>(TicketPage(ticketId: ticket.id)),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  clockOf(journey.departs),
                  style: context.text.headlineSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                Text(Fmt.dayMonth(ticket.date), style: context.text.bodySmall),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Next trip to ${context.stationName(ticket.to)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  Text(
                    'Platform ${journey.legs.first.stops.first.platform}, '
                    '${changesLabel(journey.changes).toLowerCase()}',
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (ticket.date.isSameDay(now))
              DelayPill(live)
            else
              const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}
