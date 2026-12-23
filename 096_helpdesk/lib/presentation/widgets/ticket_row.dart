import 'package:helpdesk/core/core.dart';

import '../../domain/ticket.dart';
import '../desk.dart';
import '../pages/ticket_page.dart';
import 'sla_timer.dart';
import 'tone.dart';

class TicketRow extends StatelessWidget {
  const TicketRow(
    this.ticket, {
    super.key,
    this.selected = false,
    this.onTap,
    this.onLongPress,
  });

  final Ticket ticket;
  final bool selected;

  /// Replaces opening the ticket.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Material(
      color: selected
          ? context.colors.primary.withValues(alpha: 0.10)
          : context.colors.surfaceContainerLow,
      child: InkWell(
        onTap: onTap ?? () => context.push<void>(TicketPage(id: ticket.id)),
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: context.tone(ticket.priority.color),
                width: 4,
              ),
              bottom: BorderSide(color: context.colors.outlineVariant),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Row(
                spacing: 6,
                children: [
                  Icon(
                    selected ? Icons.check_circle_rounded : ticket.channel.icon,
                    size: 15,
                    color: selected
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                  ),
                  Expanded(
                    child: Text(
                      '#${ticket.id}  ${desk.customerName(ticket.customerId)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
                  if (ticket.isMerged)
                    Pill('Merged into #${ticket.mergedInto}')
                  else
                    SlaTimer(ticket),
                ],
              ),
              Row(
                spacing: Gap.sm,
                children: [
                  Expanded(
                    child: Text(
                      ticket.subject,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                  ),
                  if (ticket.awaitsReply)
                    Tooltip(
                      message: 'Waiting for a reply',
                      child: Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              Row(
                spacing: 6,
                children: [
                  Text(
                    ticket.priority.label,
                    style: context.text.labelMedium?.copyWith(
                      color: context.tone(ticket.priority.color),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text('·', style: muted),
                  Text(ticket.topic.label, style: muted),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      spacing: 6,
                      children: [
                        if (!ticket.isUnassigned)
                          Avatar(desk.agentName(ticket.assigneeId), size: 20),
                        Flexible(
                          child: Text(
                            ticket.isUnassigned
                                ? 'No owner'
                                : desk.agentName(ticket.assigneeId),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ticket.isUnassigned
                                ? muted?.copyWith(color: context.colors.error)
                                : muted,
                          ),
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
    );
  }
}

/// Rounded, bordered group of ticket rows for detail pages.
class TicketGroup extends StatelessWidget {
  const TicketGroup(this.tickets, {super.key, this.emptyText = 'No tickets'});

  final List<Ticket> tickets;
  final String emptyText;

  @override
  Widget build(BuildContext context) => Card(
    child: tickets.isEmpty
        ? SizedBox(
            width: double.infinity,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Text(
                emptyText,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        : Column(children: [for (final t in tickets) TicketRow(t)]),
  );
}
