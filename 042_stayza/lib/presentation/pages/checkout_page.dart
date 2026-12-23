import 'package:stayza/core/core.dart';

import '../../domain/availability.dart';
import '../../domain/booking.dart';
import '../../domain/listing.dart';
import '../../domain/pricing.dart';
import '../cubits/preferences_cubit.dart';
import '../stay_context.dart';
import '../widgets/listing_card.dart';
import '../widgets/price_table.dart';
import 'calendar_page.dart';
import 'confirmed_page.dart';
import '../widgets/party_card.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.listing, required this.dates});

  final Listing listing;
  final DateSpan dates;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _promo = TextEditingController();
  late DateSpan _dates = widget.dates;
  late GuestParty _party = GuestParty(
    adults: context.read<PreferencesCubit>().state.adults.clamp(
      1,
      widget.listing.guests,
    ),
  );
  Promo? _applied;
  String? _promoError;
  bool _split = false;
  bool _saving = false;

  Listing get _home => widget.listing;

  @override
  void dispose() {
    _promo.dispose();
    super.dispose();
  }

  void _applyPromo() {
    final stays = context.read<BookingCubit>().items;
    final problem = Promo.problem(
      _promo.text,
      nights: _dates.nights,
      pastStays: stays.where((b) => !b.isCancelled).length,
    );
    setState(() {
      _promoError = problem;
      _applied = problem == null ? Promo.find(_promo.text) : null;
    });
  }

  Future<void> _changeDates() async {
    final dates = await context.push<DateSpan>(
      CalendarPage(listing: _home, initial: _dates),
    );
    if (dates == null || !mounted) return;
    setState(() => _dates = dates);
    if (_applied != null) _applyPromo();
  }

  bool get _canSplit =>
      DateSpan(DateTime.now(), _dates.from).nights > Booking.balanceDays;

  Future<void> _reserve(StayQuote quote) async {
    final cubit = context.read<BookingCubit>();
    final problem = stayProblem(
      _home,
      takenSpans(_home, cubit.items),
      _dates,
      now: DateTime.now(),
    );
    if (problem != null) {
      context.toast(problem);
      return;
    }
    setState(() => _saving = true);
    final from = _dates.from;
    final to = _dates.to;
    final id = newId();
    final booking = Booking(
      id: id,
      listingId: _home.id,
      checkIn: DateTime(from.year, from.month, from.day, _home.checkInHour),
      checkOut: DateTime(to.year, to.month, to.day, _home.checkOutHour),
      guests: _party.count,
      infants: _party.infants,
      pets: _party.pets,
      total: quote.total,
      code: id.substring(id.length - 6).toUpperCase(),
      promo: _applied?.code ?? '',
      bookedAt: DateTime.now(),
      paidCents: _split && _canSplit ? (quote.totalCents / 2).round() : null,
    );
    final saved = await cubit.add(booking);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!saved) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => ConfirmedPage(booking: booking, listing: _home),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final quote = StayQuote.between(
      _home,
      _dates.from,
      _dates.to,
      promoRate: _applied?.rate ?? 0,
    );
    final problem = _party.problemFor(_home);
    final half = (quote.totalCents / 2).round();
    final split = _split && _canSplit;
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm and pay')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: problem != null || _saving
                ? null
                : () => _reserve(quote),
            child: Text(
              'Pay ${exact((split ? half : quote.totalCents) / 100)}',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          ListingRow(_home, trailing: RatingLabel(_home.id)),
          const SectionHeader('Your stay'),
          AppCard(
            onTap: _changeDates,
            child: Row(
              children: [
                Icon(
                  Icons.calendar_month_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    '${spanLabel(_dates)}, ${plural(_dates.nights, 'night')}',
                    style: context.text.titleSmall,
                  ),
                ),
                const Icon(Icons.edit_outlined, size: 20),
              ],
            ),
          ),
          const SizedBox(height: 12),
          PartyCard(
            party: _party,
            allowPets: _home.petsAllowed,
            onChanged: (p) => setState(() => _party = p),
          ),
          if (problem != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                problem,
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const SectionHeader('Price'),
          PriceTable(quote: quote, promoCode: _applied?.code),
          const SizedBox(height: 14),
          TextField(
            controller: _promo,
            textCapitalization: TextCapitalization.characters,
            onSubmitted: (_) => _applyPromo(),
            decoration: InputDecoration(
              labelText: 'Promo code',
              helperText: _applied == null
                  ? 'Try HELLO10 or SLOW15'
                  : quote.isPromoApplied
                  ? '${_applied!.code} applied'
                  : 'Your weekly discount is already better',
              errorText: _promoError,
              suffixIcon: TextButton(
                onPressed: _applyPromo,
                child: const Text('Apply'),
              ),
            ),
          ),
          const SectionHeader('When to pay'),
          RadioGroup<bool>(
            groupValue: split,
            onChanged: (v) => setState(() => _split = v ?? false),
            child: AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  RadioListTile<bool>(
                    value: false,
                    title: const Text('Everything now'),
                    subtitle: Text(exact(quote.total)),
                  ),
                  const Divider(indent: 16),
                  RadioListTile<bool>(
                    value: true,
                    enabled: _canSplit,
                    title: const Text('Half now, half later'),
                    subtitle: Text(
                      _canSplit
                          ? 'The rest is due ${Booking.balanceDays} days '
                                'before check-in'
                          : 'Available when check-in is more than '
                                '${Booking.balanceDays} days away',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SectionHeader('Changed your mind?'),
          Text(_home.policy.summary, style: context.text.bodyLarge),
          const SizedBox(height: 14),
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
