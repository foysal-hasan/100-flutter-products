import 'package:stayza/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../../domain/pricing.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_table.dart';
import 'calendar_page.dart';

/// Moves a stay and settles the price difference.
class ChangeDatesPage extends StatefulWidget {
  const ChangeDatesPage({
    super.key,
    required this.booking,
    required this.listing,
  });

  final Booking booking;
  final Listing listing;

  @override
  State<ChangeDatesPage> createState() => _ChangeDatesPageState();
}

class _ChangeDatesPageState extends State<ChangeDatesPage> {
  late DateSpan _dates = widget.booking.span;
  bool _busy = false;

  StayQuote get _quote => StayQuote.between(
    widget.listing,
    _dates.from,
    _dates.to,
    promoRate: Promo.find(widget.booking.promo)?.rate ?? 0,
  );

  Future<void> _pick() async {
    final picked = await context.push<DateSpan>(
      CalendarPage(
        listing: widget.listing,
        initial: _dates,
        ignoreBooking: widget.booking.id,
      ),
    );
    if (picked != null && mounted) setState(() => _dates = picked);
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final booking = widget.booking;
    final home = widget.listing;
    final (from, to) = (_dates.from, _dates.to);
    final saved = await context.read<BookingCubit>().update(
      booking.copyWith(
        checkIn: DateTime(from.year, from.month, from.day, home.checkInHour),
        checkOut: DateTime(to.year, to.month, to.day, home.checkOutHour),
        total: _quote.total,
        // A split payment keeps what was paid; the balance absorbs the change.
        paidCents: booking.dueCents > 0
            ? booking.paidCents!.clamp(0, _quote.totalCents)
            : _quote.totalCents,
      ),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (!saved) return;
    context
      ..toast('Your stay moved to ${spanLabel(_dates)}')
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final isChanged = _dates != widget.booking.span;
    final difference = _quote.totalCents - widget.booking.totalCents;
    return Scaffold(
      appBar: AppBar(title: const Text('Change dates')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          ListingRow(widget.listing),
          const SectionHeader('Now'),
          Text(
            '${spanLabel(widget.booking.span)}, '
            '${exact(widget.booking.totalCents / 100)}',
            style: context.text.bodyLarge,
          ),
          const SectionHeader('New dates'),
          AppCard(
            onTap: _pick,
            child: Row(
              children: [
                Icon(
                  Icons.edit_calendar_outlined,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    isChanged
                        ? '${spanLabel(_dates)}, '
                              '${plural(_dates.nights, 'night')}'
                        : 'Pick new dates',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          if (isChanged) ...[
            const SectionHeader('New price'),
            PriceTable(quote: _quote, promoCode: widget.booking.promo),
            const SizedBox(height: 14),
            Text(
              difference == 0
                  ? 'The price stays the same.'
                  : difference > 0
                  ? '${exact(difference / 100)} more than before.'
                  : '${exact(-difference / 100)} less than before.',
              style: context.text.titleSmall?.copyWith(
                color: context.colors.primary,
              ),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton(
            onPressed: isChanged && !_busy ? _save : null,
            child: const Text('Confirm new dates'),
          ),
        ],
      ),
    );
  }
}
