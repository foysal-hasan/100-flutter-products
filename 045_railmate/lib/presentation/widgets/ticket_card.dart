import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../pages/ticket_page.dart';
import '../rail_context.dart';

class TicketCard extends StatelessWidget {
  const TicketCard({super.key, required this.ticket, required this.journey});

  final RailTicket ticket;
  final Journey journey;

  @override
  Widget build(BuildContext context) {
    final color = context.lineColor(journey.legs.first.train.lineId);
    final seats = ticket.legs.first.reservation?.label;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        padding: EdgeInsets.zero,
        onTap: () => context.push<void>(TicketPage(ticketId: ticket.id)),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 76,
                color: color,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${ticket.date.day}',
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      Fmt.pattern('MMM', ticket.date),
                      style: context.text.labelLarge?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${context.stationName(ticket.from)} to '
                        '${context.stationName(ticket.to)}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${clockOf(journey.departs)} to '
                        '${clockOf(journey.arrives)}, '
                        '${changesLabel(journey.changes).toLowerCase()}',
                      ),
                      const SizedBox(height: 10),
                      Text(
                        seats ?? 'No reservation',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Icon(Icons.qr_code_2_rounded, size: 34),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
