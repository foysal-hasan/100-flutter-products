import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/report.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import '../pages/customer_page.dart';
import 'pickers.dart';
import 'sla_timer.dart';
import 'tone.dart';

/// Subject, customer, SLA progress and the editable properties of a ticket.
class TicketHeader extends StatelessWidget {
  const TicketHeader(this.ticket, {super.key});

  final Ticket ticket;

  Future<void> _assign(BuildContext context) async {
    final desk = Desk.read(context);
    final id = await pickAssignee(context, [ticket]);
    if (id == null || !context.mounted) return;
    final name = desk.agentName(id);
    context.saveTickets(
      [ticket.assignTo(id, name, meId, DateTime.now())],
      id.isEmpty ? 'Ticket unassigned' : 'Assigned to $name',
      previous: [ticket],
    );
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final customer = desk.customer(ticket.customerId);
    final locked = ticket.isMerged;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ticket.subject, style: context.text.headlineSmall),
        const SizedBox(height: Gap.sm),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: customer == null
              ? null
              : () => context.push<void>(CustomerPage(id: customer.id)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              spacing: Gap.sm,
              children: [
                Avatar(desk.customerName(ticket.customerId), size: 28),
                Expanded(
                  child: Text(
                    customer == null
                        ? 'Deleted customer'
                        : '${customer.name}, ${customer.company}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium,
                  ),
                ),
                if (customer != null)
                  Pill(
                    customer.plan.label,
                    color: context.tone(customer.plan.color),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Card(
          child: Column(
            children: [
              _SlaBar(ticket),
              const Divider(),
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(
                      child: PopupMenuButton<TicketStatus>(
                        tooltip: 'Change status',
                        enabled: !locked,
                        itemBuilder: (_) => [
                          for (final s in TicketStatus.values)
                            PopupMenuItem(value: s, child: Text(s.label)),
                        ],
                        onSelected: (s) => context.saveTickets(
                          [ticket.changeStatus(s, meId, DateTime.now())],
                          'Status set to ${s.label}',
                          previous: [ticket],
                        ),
                        child: _Property(
                          'Status',
                          ticket.status.label,
                          context.tone(ticket.status.color),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: PopupMenuButton<Priority>(
                        tooltip: 'Change priority',
                        enabled: !locked,
                        itemBuilder: (_) => [
                          for (final p in Priority.values)
                            PopupMenuItem(value: p, child: Text(p.label)),
                        ],
                        onSelected: (p) => context.saveTickets(
                          [ticket.changePriority(p, meId, DateTime.now())],
                          'Priority set to ${p.label}',
                          previous: [ticket],
                        ),
                        child: _Property(
                          'Priority',
                          ticket.priority.label,
                          context.tone(ticket.priority.color),
                        ),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(
                      child: Tooltip(
                        message: 'Change assignee',
                        child: InkWell(
                          onTap: locked ? null : () => _assign(context),
                          child: _Property(
                            'Owner',
                            desk.agentName(ticket.assigneeId).split(' ').first,
                            ticket.isUnassigned
                                ? context.colors.error
                                : context.colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (ticket.tags.isNotEmpty) ...[
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Pill(ticket.topic.label, icon: ticket.topic.icon),
              for (final tag in ticket.tags)
                Pill('#$tag', color: context.colors.onSurfaceVariant),
            ],
          ),
        ],
      ],
    );
  }
}

class _Property extends StatelessWidget {
  const _Property(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: context.text.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall?.copyWith(color: color),
              ),
            ],
          ),
        ),
        Icon(
          Icons.unfold_more_rounded,
          size: 16,
          color: context.colors.onSurfaceVariant,
        ),
      ],
    ),
  );
}

class _SlaBar extends StatelessWidget {
  const _SlaBar(this.ticket);

  final Ticket ticket;

  @override
  Widget build(BuildContext context) {
    final sla = Desk.watch(context).sla(ticket);
    final style = SlaStyle.of(sla.state);
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Resolve within ${spanLabel(sla.target)}'
                  '${sla.policy.officeHoursOnly ? ' (office hours)' : ''}',
                  style: context.text.bodyMedium,
                ),
              ),
              SlaTimer(ticket),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: sla.usedShare,
              minHeight: 6,
              color: context.tone(style.color),
              backgroundColor: style.color.withValues(alpha: 0.15),
            ),
          ),
          Text(
            ticket.firstReplyAt == null
                ? sla.responseMissed
                      ? 'First reply is overdue'
                      : 'First reply due within ${sla.policy.responseHours}h'
                : 'First reply after '
                      '${spanLabel(ticket.firstReplyAt!.difference(ticket.createdAt))}'
                      '${sla.responseMissed ? ', over target' : ''}',
            style: context.text.bodySmall?.copyWith(
              color: sla.responseMissed
                  ? context.colors.error
                  : context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
