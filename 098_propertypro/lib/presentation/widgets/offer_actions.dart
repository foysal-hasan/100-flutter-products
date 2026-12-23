import 'package:propertypro/core/core.dart';

import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../market_scope.dart';

/// Next steps for the buyer or the agency, by role and status.
class OfferActions extends StatelessWidget {
  const OfferActions(this.offer, this.home, {super.key});

  final Offer offer;
  final Property home;

  Future<void> _accept(BuildContext context) async {
    final market = Market.read(context);
    final agency = market.prefs.isAgency;
    final price = offer.counter > 0 ? offer.counter : offer.amount;
    final sure = await context.confirm(
      title: 'Accept ${dollars(price)}?',
      message: agency
          ? 'The home goes under offer and other open offers are declined.'
          : 'You agree to buy at this price, subject to your conditions.',
      action: 'Accept',
    );
    if (!sure || !context.mounted) return;
    final result = acceptOffer(
      offer,
      home,
      market.offers,
      agency ? market.myName : 'You',
      DateTime.now(),
    );
    final offers = context.read<CollectionCubit<Offer>>()..update(result.offer);
    for (final o in result.declined) {
      await offers.update(o);
    }
    if (!context.mounted) return;
    await context.read<CollectionCubit<Property>>().update(result.home);
    if (context.mounted) context.toast('Accepted at ${dollars(price)}');
  }

  Future<void> _price(BuildContext context, {required bool agency}) async {
    final market = Market.read(context);
    final price = await context.sheet<int>(
      (_) => _PriceForm(
        title: agency ? 'Counter-offer' : 'Change your offer',
        initial: agency ? home.price : (offer.counter + offer.amount) ~/ 2,
        min: agency ? offer.amount + 1 : home.price ~/ 2,
        max: home.price * 2,
      ),
    );
    if (price == null || !context.mounted) return;
    final now = DateTime.now();
    context.updateWithUndo<Offer>(
      agency
          ? offer.counterWith(price, market.myName, now)
          : offer.revise(price, 'You', now),
      offer,
      agency ? 'Counter-offer sent' : 'New offer sent',
    );
  }

  void _close(BuildContext context, OfferStatus status, String actor) =>
      context.updateWithUndo<Offer>(
        offer.close(status, actor, DateTime.now()),
        offer,
        'Offer ${status.label.toLowerCase()}',
      );

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final agency = market.prefs.isAgency;
    final now = DateTime.now();
    final status = offer.statusAt(now);
    if (!offer.isLive(now)) {
      return status == OfferStatus.accepted
          ? Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: AppCard(
                color: context.colors.primary.withValues(alpha: 0.08),
                child: Text(
                  'Next: sign the contract, pay the deposit and move in around '
                  '${Fmt.date(offer.events.last.at.add(Duration(days: offer.closeDays)))}.',
                ),
              ),
            )
          : const SizedBox.shrink();
    }
    final yourTurn = agency
        ? status == OfferStatus.sent
        : status == OfferStatus.countered;
    return Padding(
      padding: const EdgeInsets.only(bottom: Gap.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Gap.sm,
        children: [
          if (yourTurn) ...[
            FilledButton(
              onPressed: () => _accept(context),
              child: Text(
                'Accept ${dollars(offer.counter > 0 ? offer.counter : offer.amount)}',
              ),
            ),
            Row(
              spacing: Gap.sm,
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _price(context, agency: agency),
                    child: Text(agency ? 'Counter' : 'New offer'),
                  ),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _close(
                      context,
                      agency ? OfferStatus.declined : OfferStatus.withdrawn,
                      agency ? market.myName : 'You',
                    ),
                    child: Text(agency ? 'Decline' : 'Withdraw'),
                  ),
                ),
              ],
            ),
          ] else if (agency)
            const Text('Waiting for the buyer to answer the counter-offer.')
          else
            OutlinedButton(
              onPressed: () => _close(context, OfferStatus.withdrawn, 'You'),
              child: const Text('Withdraw offer'),
            ),
        ],
      ),
    );
  }
}

class _PriceForm extends StatefulWidget {
  const _PriceForm({
    required this.title,
    required this.initial,
    required this.min,
    required this.max,
  });

  final String title;
  final int initial;
  final int min;
  final int max;

  @override
  State<_PriceForm> createState() => _PriceFormState();
}

class _PriceFormState extends State<_PriceForm> {
  final _form = GlobalKey<FormState>();
  late final _price = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _form,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Gap.lg,
      children: [
        Text(widget.title, style: context.text.titleLarge),
        TextFormField(
          controller: _price,
          autofocus: true,
          keyboardType: TextInputType.number,
          validator: Validators.number(min: widget.min, max: widget.max),
          decoration: const InputDecoration(
            labelText: 'Price',
            prefixText: r'$ ',
          ),
        ),
        FilledButton(
          onPressed: () {
            if (_form.currentState!.validate()) {
              context.pop(
                double.parse(_price.text.replaceAll(',', '')).round(),
              );
            }
          },
          child: const Text('Send'),
        ),
      ],
    ),
  );
}
