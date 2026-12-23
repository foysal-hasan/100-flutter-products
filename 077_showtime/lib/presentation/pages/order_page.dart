import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/booking_cubit.dart';
import '../widgets/office_view.dart';
import 'checkout_page.dart';

/// Second booking step: who is coming, and what to eat.
class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingCubit>();
    final state = booking.state;
    final office = context.watchOffice();
    final quote = state.quote(office.seatMap(state.screening));
    final offer = Pricing.offerFor(state.screening.startsAt);
    final isReady = state.unassigned == 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Tickets and snacks')),
      body: CollectionView<Snack>(
        builder: (context, snacks) {
          final categories = {for (final s in snacks) s.category}.toList();
          final category = _category ?? categories.firstOrNull;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text('Who is coming?', style: context.text.titleLarge),
              Text(
                isReady
                    ? '${state.seats.length} seats: '
                          '${sortSeats(state.seats).join(', ')}'
                    : state.unassigned > 0
                    ? '${state.unassigned} more to assign'
                    : 'Remove ${-state.unassigned} to match your seats',
                style: context.text.bodyMedium?.copyWith(
                  color: isReady
                      ? context.colors.onSurfaceVariant
                      : context.colors.error,
                ),
              ),
              if (offer != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Pill(
                    '${offer.label}: ${offer.percent}% off every ticket',
                    icon: Icons.local_offer_rounded,
                    color: context.amber,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              for (final fare in Fare.values)
                _PickRow(
                  title: fare.label,
                  subtitle: fare.isAllowedFor(state.movie)
                      ? fare.detail
                      : 'Not admitted to R-rated films',
                  cents: Pricing.fareCents(fare, state.screening),
                  value: state.fares[fare] ?? 0,
                  max: fare.isAllowedFor(state.movie) ? state.seats.length : 0,
                  onChanged: (n) => booking.setFare(fare, n),
                ),
              const SectionHeader('Skip the snack queue'),
              ChoiceChips<String?>(
                values: categories,
                selected: category,
                labelOf: (c) => c ?? '',
                onSelected: (c) => setState(() => _category = c),
              ),
              const SizedBox(height: 6),
              for (final snack in snacks.where((s) => s.category == category))
                _PickRow(
                  title: snack.name,
                  subtitle: snack.detail,
                  cents: snack.cents,
                  value: state.snacks[snack] ?? 0,
                  max: 10,
                  onChanged: (n) => booking.setSnack(snack, n),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton(
            onPressed: isReady
                ? () => context.push<void>(
                    BlocProvider<BookingCubit>.value(
                      value: booking,
                      child: const CheckoutPage(),
                    ),
                  )
                : null,
            child: Text(
              'Review order, ${Fmt.money(quote.subtotalCents / 100)}',
            ),
          ),
        ),
      ),
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.title,
    required this.subtitle,
    required this.cents,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int cents;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.text.titleMedium),
              Text(
                subtitle,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Text(Fmt.money(cents / 100), style: context.text.titleSmall),
        const SizedBox(width: 12),
        QuantityStepper(value: value, min: 0, max: max, onChanged: onChanged),
      ],
    ),
  );
}
