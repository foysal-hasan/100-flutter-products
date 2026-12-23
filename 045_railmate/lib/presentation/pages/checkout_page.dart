import 'package:railmate/core/core.dart';

import '../../domain/fares.dart';
import '../../domain/journey.dart';
import '../../domain/network.dart';
import '../../domain/seats.dart';
import '../../domain/ticket.dart';
import '../cubits/preferences_cubit.dart';
import '../rail_context.dart';
import '../widgets/plan_form.dart';
import '../widgets/rail_bits.dart';
import 'seat_page.dart';
import 'ticket_page.dart';

/// Seats for every train and payment.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.journey,
    required this.query,
    required this.type,
    required this.coach,
    required this.cents,
    this.passId,
  });

  final Journey journey;
  final PlanQuery query;
  final FareType type;
  final CoachClass coach;
  final int cents;
  final String? passId;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late final List<SeatReservation?> _seats = [
    for (final leg in widget.journey.legs)
      SeatPlan.suggest(
        coach: widget.coach,
        count: _count,
        wish: context.read<PreferencesCubit>().state.seat,
        isTaken: (coach, seat) => _isTaken(leg, coach, seat),
      ),
  ];
  bool _saving = false;

  int get _count => widget.query.adults + widget.query.children;

  bool _isTaken(JourneyLeg leg, String coach, int seat) =>
      SeatPlan.isTaken(leg.train.id, widget.query.date, coach, seat) ||
      context.read<TicketCubit>().items.any(
        (t) =>
            !t.isRefunded &&
            t.date.isSameDay(widget.query.date) &&
            t.legs.any(
              (l) =>
                  l.trainId == leg.train.id &&
                  l.reservation?.coach == coach &&
                  l.reservation!.seats.contains(seat),
            ),
      );

  Future<void> _change(int index) async {
    final leg = widget.journey.legs[index];
    final picked = await context.push<SeatReservation>(
      SeatPage(
        train: leg.train,
        coach: widget.coach,
        count: _count,
        initial: _seats[index],
        isTaken: (coach, seat) => _isTaken(leg, coach, seat),
      ),
    );
    if (picked != null && mounted) setState(() => _seats[index] = picked);
  }

  Future<void> _pay() async {
    setState(() => _saving = true);
    final id = newId();
    final ticket = RailTicket(
      id: 'RT${id.substring(id.length - 5).toUpperCase()}',
      legs: [
        for (final (i, leg) in widget.journey.legs.indexed)
          TicketLeg(
            trainId: leg.train.id,
            from: leg.from,
            to: leg.to,
            reservation: _seats[i],
          ),
      ],
      date: widget.query.date,
      type: widget.type,
      coach: widget.coach,
      cents: widget.cents,
      boughtAt: DateTime.now(),
      adults: widget.query.adults,
      children: widget.query.children,
      passId: widget.passId,
    );
    final saved = await context.read<TicketCubit>().add(ticket);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    context.toast('Your ticket is ready');
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => TicketPage(ticketId: ticket.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final journey = widget.journey;
    final fee = widget.type.refundFee;
    return Scaffold(
      appBar: AppBar(title: const Text('Seats and payment')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _saving ? null : _pay,
            child: Text(
              widget.cents == 0
                  ? 'Reserve with my pass'
                  : 'Pay ${price(widget.cents)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          for (final (i, leg) in journey.legs.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                onTap: () => _change(i),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_seat_rounded,
                      color: context.lineColor(leg.train.lineId),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _seats[i]?.label ?? 'No seats left to reserve',
                            style: context.text.titleMedium,
                          ),
                          Text(
                            '${leg.train.name}, ${clockOf(leg.departs)} to '
                            '${context.stationName(leg.to)}',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Change',
                      style: context.text.labelLarge?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SectionHeader('Summary'),
          AppCard(
            child: Column(
              children: [
                ValueRow(
                  'Route',
                  '${context.stationName(journey.from)} to '
                      '${context.stationName(journey.to)}',
                ),
                ValueRow('Date', Fmt.weekday(widget.query.date)),
                ValueRow(
                  'Travellers',
                  [
                    plural(widget.query.adults, 'adult'),
                    if (widget.query.children > 0)
                      '${widget.query.children} under 16',
                  ].join(', '),
                ),
                ValueRow(
                  'Ticket',
                  widget.passId != null
                      ? 'Season pass'
                      : '${widget.coach.label} ${widget.type.label}',
                ),
                const Divider(height: 18),
                ValueRow('Total', price(widget.cents), isStrong: true),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.passId != null
                ? 'Seats are free with your pass.'
                : fee == null
                ? 'Advance tickets cannot be handed back.'
                : 'You can hand this ticket back until departure for a fee of '
                      '${price(fee)}.',
          ),
          const SizedBox(height: 4),
          Text(
            'This is a demo. No card is charged.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
