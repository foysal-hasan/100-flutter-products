import 'package:railmate/core/core.dart';

import '../../domain/live.dart';
import '../../domain/network.dart';
import '../../domain/ticket.dart';
import '../rail_context.dart';
import '../widgets/rail_bits.dart';

/// Delay compensation for one trip.
class ClaimPage extends StatefulWidget {
  const ClaimPage({super.key, required this.ticketId});

  final String ticketId;

  @override
  State<ClaimPage> createState() => _ClaimPageState();
}

class _ClaimPageState extends State<ClaimPage> {
  bool _wasOnBoard = false;
  bool _busy = false;

  Future<void> _submit(RailTicket ticket, int amount) async {
    setState(() => _busy = true);
    final done = await context.read<TicketCubit>().update(
      ticket.copyWith(claimCents: amount),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    context
      ..toast('Claim sent, ${price(amount)} is on its way')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final ticket = context.select((TicketCubit c) => c.byId(widget.ticketId));
    final journey = ticket == null ? null : context.journeyOf(ticket);
    if (ticket == null || journey == null) return const Scaffold();
    final trains = context.watch<TrainCubit>().items;
    final delay = arrivalDelay(journey, ticket.date, trains);
    final amount = ticket.claimable(journey, trains, DateTime.now());
    final last = ticket.arrivalOf(journey).add(RailTicket.claimWindow);
    return Scaffold(
      appBar: AppBar(title: const Text('Delay compensation')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  price(amount),
                  style: context.text.displaySmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
                Text(
                  '${Fmt.percent(compensationShare(delay))} of '
                  '${price(ticket.cents)}',
                  style: context.text.bodyLarge,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          AppCard(
            child: Column(
              children: [
                ValueRow(
                  'Trip',
                  '${context.stationName(ticket.from)} to '
                      '${context.stationName(ticket.to)}',
                ),
                ValueRow('Date', Fmt.date(ticket.date)),
                ValueRow('Planned arrival', clockOf(journey.arrives)),
                ValueRow('Real arrival', clockOf(journey.arrives + delay)),
                ValueRow('Claim until', Fmt.date(last)),
              ],
            ),
          ),
          const SectionHeader('How much you get'),
          for (final (minutes, label) in const [
            (15, '15 minutes or more'),
            (30, '30 minutes or more'),
            (60, 'One hour or more'),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Icon(
                    compensationShare(delay) == compensationShare(minutes)
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    size: 20,
                    color: context.colors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(label, style: context.text.bodyLarge)),
                  Text(
                    Fmt.percent(compensationShare(minutes)),
                    style: context.text.titleSmall,
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('I travelled on this train'),
            value: _wasOnBoard,
            onChanged: (v) => setState(() => _wasOnBoard = v ?? false),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: _wasOnBoard && amount > 0 && !_busy
                ? () => _submit(ticket, amount)
                : null,
            child: const Text('Send claim'),
          ),
        ],
      ),
    );
  }
}
