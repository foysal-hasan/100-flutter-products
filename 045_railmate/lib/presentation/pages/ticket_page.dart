import 'package:railmate/core/core.dart';

import '../../domain/journey.dart';
import '../../domain/live.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../rail_context.dart';
import '../widgets/journey_legs.dart';
import '../widgets/rail_bits.dart';
import '../widgets/ticket_code.dart';
import 'claim_page.dart';

class TicketPage extends StatelessWidget {
  const TicketPage({super.key, required this.ticketId});

  final String ticketId;

  Future<void> _refund(
    BuildContext context,
    RailTicket ticket,
    int amount,
  ) async {
    final cubit = context.read<TicketCubit>();
    final confirmed = await context.confirm(
      title: 'Hand back this ticket?',
      message:
          'You get ${price(amount)} of ${price(ticket.cents)} back and your '
          'seats are released.',
      action: 'Hand back',
    );
    if (!confirmed) return;
    final done = await cubit.update(ticket.copyWith(refundCents: amount));
    if (done && context.mounted) context.toast('Ticket refunded');
  }

  @override
  Widget build(BuildContext context) {
    final ticket = context.select((TicketCubit c) => c.byId(ticketId));
    final journey = ticket == null ? null : context.journeyOf(ticket);
    if (ticket == null || journey == null) return const Scaffold();
    final now = DateTime.now();
    final phase = ticket.phase(journey, now);
    final trains = context.watch<TrainCubit>().items;
    final refund = ticket.refundAt(journey, now);
    final claim = ticket.claimable(journey, trains, now);
    return Scaffold(
      appBar: AppBar(title: Text(ticket.id)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          _Pass(ticket: ticket, journey: journey, phase: phase),
          if (claim > 0) ...[
            const SizedBox(height: 14),
            AppCard(
              color: lateColor.withValues(alpha: 0.10),
              onTap: () => context.push<void>(ClaimPage(ticketId: ticket.id)),
              child: Row(
                children: [
                  const Icon(Icons.payments_outlined, color: lateColor),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'You arrived ${arrivalDelay(journey, ticket.date, trains)} '
                      'minutes late. Claim ${price(claim)}.',
                      style: context.text.titleSmall,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
          if (ticket.claimCents != null) ...[
            const SizedBox(height: 14),
            AppCard(
              color: onTimeColor.withValues(alpha: 0.10),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: onTimeColor),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '${price(ticket.claimCents!)} delay compensation claimed',
                      style: context.text.titleSmall,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SectionHeader('Your trains'),
          JourneyLegs(
            journey: journey,
            date: ticket.date,
            reservations: [for (final l in ticket.legs) l.reservation],
          ),
          const SectionHeader('Details'),
          AppCard(
            child: Column(
              children: [
                ValueRow(
                  'Ticket',
                  ticket.passId != null
                      ? 'Season pass'
                      : '${ticket.coach.label} ${ticket.type.label}',
                ),
                ValueRow(
                  'Paid',
                  ticket.passId == null
                      ? price(ticket.cents)
                      : 'With your pass',
                ),
                ValueRow('Bought', Fmt.date(ticket.boughtAt)),
                if (ticket.isRefunded)
                  ValueRow('Refunded', price(ticket.refundCents!)),
              ],
            ),
          ),
          if (phase == TicketPhase.upcoming) ...[
            const SizedBox(height: 16),
            if (refund != null)
              OutlinedButton(
                onPressed: () => _refund(context, ticket, refund),
                child: Text('Hand back for ${price(refund)}'),
              )
            else
              Text(
                ticket.cents == 0
                    ? 'Reservations with a pass simply expire.'
                    : 'Advance tickets cannot be handed back.',
                textAlign: TextAlign.center,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Ticket face with the code to show on the train.
class _Pass extends StatelessWidget {
  const _Pass({
    required this.ticket,
    required this.journey,
    required this.phase,
  });

  final RailTicket ticket;
  final Journey journey;
  final TicketPhase phase;

  @override
  Widget build(BuildContext context) {
    final color = context.lineColor(journey.legs.first.train.lineId);
    final isValid =
        phase == TicketPhase.upcoming || phase == TicketPhase.travelling;
    const white = Colors.white;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Container(
            color: isValid ? color : const Color(0xFF6B7280),
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                for (final (id, minutes, isEnd) in [
                  (ticket.from, journey.departs, false),
                  (ticket.to, journey.arrives, true),
                ])
                  Expanded(
                    child: Column(
                      crossAxisAlignment: isEnd
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      children: [
                        Text(
                          clockOf(minutes),
                          style: context.text.headlineLarge?.copyWith(
                            color: white,
                          ),
                        ),
                        Text(
                          context.stationName(id),
                          textAlign: isEnd ? TextAlign.end : null,
                          style: context.text.titleMedium?.copyWith(
                            color: white,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  Fmt.pattern('EEEE, d MMMM y', ticket.date),
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 16),
                if (isValid)
                  TicketCode(data: '${ticket.id}${ticket.from}${ticket.to}')
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      phase == TicketPhase.refunded
                          ? 'Refunded'
                          : 'This trip is complete',
                      style: context.text.titleLarge?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                const SizedBox(height: 14),
                Text(
                  [
                    plural(ticket.adults, 'adult'),
                    if (ticket.children > 0) '${ticket.children} under 16',
                    ticket.coach.label,
                  ].join(', '),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
