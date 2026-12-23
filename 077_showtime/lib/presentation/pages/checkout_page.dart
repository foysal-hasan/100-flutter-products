import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../../domain/payment_card.dart';
import '../cubits/booking_cubit.dart';
import '../widgets/discount_section.dart';
import '../widgets/office_view.dart';
import '../widgets/price_lines.dart';
import 'cards_page.dart';
import 'ticket_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _isPaying = false;
  String? _cardId;

  /// The chosen card, else the default, else any valid one.
  PaymentCard? _card(List<PaymentCard> cards) {
    final valid = cards.where((c) => !c.isExpired(DateTime.now())).toList();
    return valid.where((c) => c.id == _cardId).firstOrNull ??
        valid.where((c) => c.isDefault).firstOrNull ??
        valid.firstOrNull;
  }

  Future<void> _pay(Quote quote, PaymentCard card) async {
    final now = DateTime.now();
    final booking = context.read<BookingCubit>();
    if (!booking.state.screening.isOnSale(now)) {
      context.toast('This screening has started. Choose another time.');
      return;
    }
    setState(() => _isPaying = true);
    final ticket = booking.checkout(quote, card.label, now);
    final isSaved = await context.read<CollectionCubit<Ticket>>().add(ticket);
    if (!mounted) return;
    if (!isSaved) {
      setState(() => _isPaying = false);
      return;
    }
    await Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => TicketPage(id: ticket.id, isNew: true)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final office = context.watchOffice();
    final state = context.watch<BookingCubit>().state;
    final quote = state.quote(office.seatMap(state.screening));
    final card = _card(context.watch<CollectionCubit<PaymentCard>>().items);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(state.movie.title, style: context.text.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '${office.cinema(state.screening.cinemaId)?.name}, screen '
            '${state.screening.screen}\n'
            '${Fmt.weekday(state.screening.startsAt)} at '
            '${Fmt.time(state.screening.startsAt)}, seats '
            '${sortSeats(state.seats).join(', ')}',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          const SectionHeader('Discount'),
          DiscountSection(balance: office.loyalty.balance),
          const SectionHeader('Pay with'),
          AppCard(
            onTap: () async {
              final id = await context.push<String>(
                const CardsPage(isPicking: true),
              );
              if (id != null && mounted) setState(() => _cardId = id);
            },
            child: Row(
              children: [
                const Icon(Icons.credit_card_rounded),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    card?.label ?? 'Add a card to pay',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SectionHeader('Summary'),
          PriceLines(quote: quote, tier: state.tier),
          const SizedBox(height: 14),
          Text(
            'You earn ${Loyalty.pointsFor(quote.totalCents - quote.feeCents, state.tier)} '
            'points. Free cancellation until two hours before the film, minus '
            'the booking fee.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          child: FilledButton(
            onPressed: _isPaying || card == null
                ? null
                : () => _pay(quote, card),
            child: Text(
              _isPaying
                  ? 'Booking...'
                  : 'Pay ${Fmt.money(quote.totalCents / 100)}',
            ),
          ),
        ),
      ),
    );
  }
}
