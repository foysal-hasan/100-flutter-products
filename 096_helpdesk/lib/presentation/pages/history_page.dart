import 'package:helpdesk/core/core.dart';

import '../../domain/ticket.dart';
import '../desk.dart';

/// Audit trail of one ticket, newest first.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final desk = Desk.watch(context);
    final ticket = context.watch<CollectionCubit<Ticket>>().byId(ticketId);
    final events = (ticket?.events ?? const <TicketEvent>[]).reversed.toList();
    return Scaffold(
      appBar: AppBar(title: Text('Audit trail #$ticketId')),
      body: events.isEmpty
          ? const EmptyState(icon: Icons.history_rounded, title: 'No history')
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: events.length,
              itemBuilder: (context, i) {
                final e = events[i];
                final name = desk.personName(e.actorId);
                final newDay = i == 0 || !events[i - 1].at.isSameDay(e.at);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (newDay)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          Fmt.weekday(e.at),
                          style: context.text.labelLarge?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: Gap.md,
                        children: [
                          Column(
                            children: [
                              Avatar(name, size: 32),
                              Expanded(
                                child: VerticalDivider(
                                  color: context.colors.outlineVariant,
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      text: name,
                                      style: context.text.titleSmall,
                                      children: [
                                        TextSpan(
                                          text: ' ${e.text}',
                                          style: context.text.bodyMedium,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '${Fmt.time(e.at)} · ${Fmt.ago(e.at)}',
                                    style: context.text.bodySmall?.copyWith(
                                      color: context.colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}
