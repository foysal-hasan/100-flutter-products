import 'package:ridewave/core/core.dart';

import '../../domain/ride.dart';
import '../../domain/support.dart';
import '../widgets/bits.dart';
import '../widgets/message_sheet.dart';
import 'receipt_page.dart';

/// Conversation with support about one trip.
class TicketPage extends StatefulWidget {
  const TicketPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send(Ticket ticket, String text) async {
    if (text.trim().isEmpty) return;
    _text.clear();
    await context.read<CollectionCubit<Ticket>>().update(
      ticket.reply(TicketMessage(text: text.trim(), at: DateTime.now())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tickets = context.watch<CollectionCubit<Ticket>>();
    final ticket = tickets.byId(widget.ticketId);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.support_agent_rounded,
          title: 'Request not found',
        ),
      );
    }
    final ride = context.watch<CollectionCubit<Ride>>().byId(ticket.rideId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request'),
        actions: [
          if (!ticket.resolved)
            TextButton(
              onPressed: () async {
                if (await context.confirm(
                  title: 'Mark as resolved?',
                  message: 'You can still read the conversation.',
                  action: 'Resolve',
                )) {
                  await tickets.update(ticket.close());
                }
              },
              child: const Text('Resolve'),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                Text(ticket.topic.label, style: context.text.headlineSmall),
                const SizedBox(height: Gap.md),
                if (ride != null)
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    onTap: () =>
                        context.push<void>(ReceiptPage(rideId: ride.id)),
                    child: RowTile(
                      leading: IconBadge(rideIcon(ride.type)),
                      title: ride.destination.name,
                      subtitle:
                          '${Fmt.weekday(ride.date)}, ${Fmt.time(ride.date)}',
                      trailing: const Icon(Icons.chevron_right_rounded),
                    ),
                  ),
                const SizedBox(height: Gap.xl),
                for (final m in ticket.messages) ...[
                  Align(
                    alignment: m.fromRider
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
                      child: Text(
                        '${m.fromRider ? 'You' : 'RideWave support'}, '
                        '${Fmt.dayMonth(m.at)} ${Fmt.time(m.at)}',
                        style: context.text.labelSmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  MessageBubble(message: m),
                ],
                if (!ticket.resolved && !ticket.hasReply)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      'Sent. Support usually answers within a day.',
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: ticket.resolved
                  ? const Pill('Resolved', icon: Icons.check_circle_rounded)
                  : MessageField(
                      controller: _text,
                      onSend: (text) => _send(ticket, text),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
