import 'package:campnest/core/core.dart';

import '../../domain/booking.dart';
import '../../domain/site.dart';
import '../../domain/stay.dart';
import '../camp_desk.dart';
import '../widgets/bits.dart';
import '../widgets/camp_scene.dart';
import '../widgets/price_card.dart';
import 'booking_page.dart';

/// Extras, note and final price. Confirms a new stay or a change.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({
    super.key,
    required this.site,
    required this.draft,
    this.existing,
  });

  final Campsite site;
  final StayDraft draft;
  final Booking? existing;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  late StayDraft _draft = widget.draft;
  final _note = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _toggle(Extra extra) {
    final next = {..._draft.extras};
    if (!next.remove(extra)) next.add(extra);
    setState(() => _draft = _draft.copyWith(extras: next));
  }

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final existing = widget.existing;
    final total = StayQuote.of(widget.site, _draft).total;
    if (existing != null) {
      final saved = await context.read<CollectionCubit<Booking>>().update(
        existing.change(_draft, total),
      );
      if (!mounted) return;
      if (!saved) return setState(() => _busy = false);
      context.toast('Your stay was updated');
      navigator
        ..pop()
        ..pop();
      return;
    }
    final booking = await context.book(widget.site, _draft, _note.text.trim());
    if (!mounted) return;
    if (booking == null) return setState(() => _busy = false);
    await navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(
        builder: (_) => BookingPage(bookingId: booking.id, celebrate: true),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final site = widget.site;
    final existing = widget.existing;
    final quote = StayQuote.of(site, _draft);
    final difference = quote.total - (existing?.paidCents ?? 0);
    final dates = _draft.dates;
    return Scaffold(
      appBar: AppBar(
        title: Text(existing == null ? 'Review and book' : 'Review changes'),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: FilledButton(
            onPressed: _busy ? null : _confirm,
            child: Text(
              existing == null
                  ? 'Book for ${cents(quote.total)}'
                  : difference == 0
                  ? 'Save changes'
                  : difference > 0
                  ? 'Pay ${cents(difference)} more'
                  : 'Save, ${cents(-difference)} back',
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              spacing: 14,
              children: [
                SizedBox(
                  width: 92,
                  height: 92,
                  child: CampScene(
                    region: site.region,
                    seed: site.id.hashCode % 97,
                    radius: 14,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(site.name, style: context.text.titleLarge),
                      Text(
                        '${Fmt.weekday(dates.start)} to '
                        '${Fmt.weekday(dates.end)}',
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_draft.plot!.type.label} ${_draft.plot!.number}, '
                        '${_draft.guests} guests'
                        '${_draft.pets == 0 ? '' : ', ${_draft.pets} pet'}',
                        style: context.text.titleSmall?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Make it easier'),
          Card(
            child: Column(
              children: [
                for (final (i, e) in Extra.values.indexed) ...[
                  if (i > 0) const Divider(indent: 16),
                  CheckboxListTile(
                    title: Text(
                      '${e.label}, '
                      '${cents(e.costFor(_draft.guests, dates.nights))}',
                    ),
                    subtitle: Text(e.about),
                    value: _draft.extras.contains(e),
                    onChanged: (_) => _toggle(e),
                  ),
                ],
              ],
            ),
          ),
          if (existing == null) ...[
            const SizedBox(height: Gap.lg),
            TextField(
              controller: _note,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Message to ${site.host}',
                hintText: 'Arrival time, allergies, anything useful',
              ),
            ),
          ],
          const SectionHeader('Price'),
          PriceCard(quote: quote, nights: dates.nights),
          const SizedBox(height: Gap.md),
          AppCard(
            child: RowTile(
              padding: EdgeInsets.zero,
              leading: IconBadge(
                Icons.undo_rounded,
                color: context.colors.tertiary,
              ),
              title: '${site.policy.label} cancellation',
              subtitle:
                  'Free until '
                  '${Fmt.weekday(dates.start.subtract(Duration(days: site.policy.fullDays)))}',
            ),
          ),
        ],
      ),
    );
  }
}
