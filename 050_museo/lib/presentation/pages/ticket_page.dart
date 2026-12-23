import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../../domain/visit.dart';
import '../widgets/barcode.dart';
import '../widgets/bits.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.ticketId, this.isNew = false});

  final String ticketId;
  final bool isNew;

  Future<void> _cancel(BuildContext context, Ticket ticket) async {
    final cubit = context.read<CollectionCubit<Ticket>>();
    final confirmed = await context.confirm(
      title: 'Cancel this ticket?',
      message: ticket.paidCents == 0
          ? 'Your places are released.'
          : '${cents(ticket.paidCents)} is refunded in full.',
      action: 'Cancel ticket',
    );
    if (confirmed && await cubit.update(ticket.cancel()) && context.mounted) {
      context.toast('Ticket cancelled');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ticket = context.watch<CollectionCubit<Ticket>>().byId(ticketId);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.confirmation_number_outlined,
          title: 'Ticket not found',
        ),
      );
    }
    final now = DateTime.now();
    final show = context.watch<CollectionCubit<Exhibition>>().byId(
      ticket.exhibitionId,
    );
    final valid = ticket.isUpcoming(now);
    return Scaffold(
      appBar: AppBar(title: Text(isNew ? 'See you soon' : 'Ticket')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: valid
                      ? const Color(0xFF7C2D12)
                      : const Color(0xFF57534E),
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.cancelled
                            ? 'Cancelled'
                            : valid
                            ? 'Entry from'
                            : 'Used',
                        style: context.text.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        Fmt.time(ticket.at),
                        style: context.text.displayMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        Fmt.pattern('EEEE, d MMMM y', ticket.at),
                        style: context.text.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      InfoRow('Visitors', ticket.party.label),
                      InfoRow('Exhibition', show?.title ?? 'All galleries'),
                      InfoRow(
                        ticket.cancelled ? 'Refunded' : 'Paid',
                        cents(ticket.paidCents),
                      ),
                      if (valid) ...[
                        const Divider(height: 30),
                        Barcode(ticket.code),
                      ],
                      const SizedBox(height: 8),
                      Text(
                        ticket.code,
                        style: context.text.titleMedium?.copyWith(
                          letterSpacing: 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (valid)
            Text(
              'Come within 30 minutes of your entry time and stay as long as '
              'you like. We close at ${Fmt.time(Hours.closes(ticket.at))}.',
              textAlign: TextAlign.center,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: Gap.md),
          if (ticket.canCancel(now))
            TextButton(
              onPressed: () => _cancel(context, ticket),
              child: Text(
                'Cancel and refund',
                style: TextStyle(color: context.colors.error),
              ),
            )
          else if (valid)
            const Text(
              'Tickets can be cancelled until the day before.',
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}
