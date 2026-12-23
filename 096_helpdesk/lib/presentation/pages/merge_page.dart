import 'package:helpdesk/core/core.dart';

import '../../domain/people.dart';
import '../../domain/ticket.dart';
import '../../domain/ticket_actions.dart';
import '../desk.dart';
import '../widgets/ticket_row.dart';

/// Chooses the ticket that [ticket] continues in. Pops its number.
class MergePage extends StatelessWidget {
  const MergePage({super.key, required this.ticket});

  final Ticket ticket;

  Future<void> _merge(BuildContext context, Ticket target) async {
    final sure = await context.confirm(
      title: 'Merge into #${target.id}?',
      message:
          'All messages move to "${target.subject}" and #${ticket.id} is '
          'closed.',
      action: 'Merge',
    );
    if (!sure || !context.mounted) return;
    final (source, merged) = mergeTickets(ticket, target, meId, DateTime.now());
    context
      ..saveTickets(
        [source, merged],
        '#${ticket.id} merged into #${target.id}',
        previous: [ticket, target],
      )
      ..pop(target.id);
  }

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final targets = desk.tickets
        .where((t) => mergeProblem(ticket, t) == null)
        .toList();
    return Scaffold(
      appBar: AppBar(title: Text('Merge #${ticket.id}')),
      body: targets.isEmpty
          ? EmptyState(
              icon: Icons.merge_rounded,
              title: 'Nothing to merge with',
              message:
                  '${desk.customerName(ticket.customerId)} has no other '
                  'tickets.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Pick the ticket that keeps the conversation. Only tickets '
                  'from ${desk.customerName(ticket.customerId)} are listed.',
                  style: context.text.bodyMedium,
                ),
                const SizedBox(height: Gap.lg),
                Card(
                  child: Column(
                    children: [
                      for (final t in targets)
                        TicketRow(t, onTap: () => _merge(context, t)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
