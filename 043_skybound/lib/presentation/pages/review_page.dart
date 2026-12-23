import 'package:skybound/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/draft.dart';
import '../cubits/draft_cubit.dart';
import '../flyer_context.dart';
import '../widgets/flight_card.dart';
import '../widgets/rows.dart';
import 'booking_page.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  bool _useMiles = false;
  bool _acceptsRules = false;
  bool _saving = false;

  Future<void> _pay(TripDraft draft, int miles) async {
    final now = DateTime.now();
    final cubit = context.read<BookingCubit>();
    final taken = [
      for (final (i, (flight, date)) in draft.flights.indexed)
        ...draft.seats[i].where((s) => context.isSeatTaken(flight.id, date, s)),
    ];
    if (taken.isNotEmpty) {
      context.toast('Seat ${taken.first} was just taken. Choose another.');
      return;
    }
    setState(() => _saving = true);
    final booking = Booking(
      id: newReference(),
      legs: [
        for (final (i, (flight, date)) in draft.flights.indexed)
          Leg(flightId: flight.id, date: date, seats: draft.seats[i]),
      ],
      passengers: draft.passengers,
      cabin: draft.query.cabin,
      family: draft.family,
      total: draft.copyWith(miles: miles).total(now),
      bookedAt: now,
      bags: draft.bags,
      hasPriority: draft.hasPriority,
      milesUsed: miles,
    );
    final saved = await cubit.add(booking);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    context.toast('Booked. Your reference is ${booking.id}.');
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => BookingPage(bookingId: booking.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final draft = context.watch<DraftCubit>().state;
    if (draft == null) return const Scaffold();
    final now = DateTime.now();
    final available = draft.maxMiles(now, context.watchMiles().balance);
    final miles = _useMiles ? available : 0;
    final total = draft.copyWith(miles: miles).total(now);
    return Scaffold(
      appBar: AppBar(title: const Text('Review and pay')),
      bottomNavigationBar: StepBar(
        label: 'Total for ${plural(draft.passengers.length, 'traveller')}',
        value: dollars(total),
        action: 'Pay now',
        onPressed: _acceptsRules && !_saving ? () => _pay(draft, miles) : null,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            child: Column(
              children: [
                for (final (i, (flight, date)) in draft.flights.indexed) ...[
                  if (i > 0) const Divider(height: 24),
                  Row(
                    children: [
                      AirlineMark(flight),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${flight.origin.city} to '
                              '${flight.destination.city}',
                              style: context.text.titleSmall,
                            ),
                            Text(
                              '${Fmt.weekday(date)}, '
                              '${clockOf(flight.departs)}, '
                              'seats ${draft.seats[i].join(', ')}',
                              style: context.text.bodySmall?.copyWith(
                                color: context.colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SectionHeader('Travellers'),
          AppCard(
            child: Column(
              children: [
                for (final p in draft.passengers)
                  ValueRow(p.name, p.type.label),
              ],
            ),
          ),
          const SectionHeader('Price'),
          AppCard(
            child: Column(
              children: [
                ValueRow(
                  '${draft.query.cabin.label} ${draft.family.label} fares',
                  dollars(draft.faresIn(now)),
                ),
                if (draft.seatCost > 0)
                  ValueRow('Seats', dollars(draft.seatCost)),
                if (draft.bagCost > 0) ValueRow('Bags', dollars(draft.bagCost)),
                if (draft.priorityCost > 0)
                  ValueRow('Priority', dollars(draft.priorityCost)),
                if (miles > 0)
                  ValueRow(
                    '${Fmt.number(miles)} miles',
                    '-${dollars(miles ~/ Booking.milesPerDollar)}',
                  ),
                const Divider(height: 18),
                ValueRow('Total', dollars(total), isStrong: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pay part with miles'),
              subtitle: Text(
                available == 0
                    ? 'You need at least ${Booking.milesPerDollar} miles'
                    : '${Fmt.number(available)} miles save '
                          '${dollars(available ~/ Booking.milesPerDollar)}. '
                          'Miles cover up to half.',
              ),
              value: _useMiles && available > 0,
              onChanged: available == 0
                  ? null
                  : (v) => setState(() => _useMiles = v),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              'I accept the ${draft.family.label} fare rules. Bookings can be '
              'cancelled free of charge within 24 hours when departure is at '
              'least 7 days away.',
              style: context.text.bodyMedium,
            ),
            value: _acceptsRules,
            onChanged: (v) => setState(() => _acceptsRules = v ?? false),
          ),
          Text(
            'Demo booking. No card is charged.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
