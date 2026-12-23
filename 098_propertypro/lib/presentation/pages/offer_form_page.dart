import 'package:propertypro/core/core.dart';

import '../../domain/market.dart';
import '../../domain/offer.dart';
import '../../domain/property.dart';
import '../market_scope.dart';
import '../widgets/home_card.dart';
import '../widgets/money_widgets.dart';
import 'offer_page.dart';

class OfferFormPage extends StatefulWidget {
  const OfferFormPage({super.key, required this.home});

  final Property home;

  @override
  State<OfferFormPage> createState() => _OfferFormPageState();
}

class _OfferFormPageState extends State<OfferFormPage> {
  final _form = GlobalKey<FormState>();
  late final _amount = TextEditingController(text: '${widget.home.price}')
    ..addListener(() => setState(() {}));
  final _message = TextEditingController();
  double _deposit = 20;
  int _days = 60;
  Set<Condition> _conditions = {Condition.finance, Condition.inspection};

  @override
  void dispose() {
    _amount.dispose();
    _message.dispose();
    super.dispose();
  }

  int? get _value => int.tryParse(_amount.text.replaceAll(RegExp('[, ]'), ''));

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final amount = _value!;
    final sure = await context.confirm(
      title: 'Offer ${dollars(amount)}?',
      message:
          'The seller has 72 hours to answer. You can withdraw until they '
          'accept.',
      action: 'Send offer',
    );
    if (!sure || !mounted) return;
    final now = DateTime.now();
    final offer = Offer(
      id: newId(),
      propertyId: widget.home.id,
      amount: amount,
      depositPercent: _deposit.round(),
      closeDays: _days,
      conditions: _conditions,
      message: _message.text.trim(),
      expiresAt: now.add(Offer.answerTime),
      events: [ListingEvent(now, 'You', 'offered ${dollars(amount)}')],
    );
    if (!await context.read<CollectionCubit<Offer>>().add(offer) || !mounted) {
      return;
    }
    await Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute(builder: (_) => OfferPage(id: offer.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final market = Market.watch(context);
    final home = widget.home;
    final amount = _value ?? 0;
    final share = amount / home.price;
    final estimate = estimateValue(home, market.homes);
    final deposit = (amount * _deposit / 100).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Make an offer')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            onPressed: _send,
            child: Text(
              amount == 0 ? 'Send offer' : 'Offer ${dollars(amount)}',
            ),
          ),
        ),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            HomeRow(home, onTap: () => context.pop<void>()),
            const SizedBox(height: Gap.lg),
            TextFormField(
              controller: _amount,
              style: context.text.headlineSmall,
              keyboardType: TextInputType.number,
              validator: Validators.number(
                min: home.price ~/ 2,
                max: home.price * 2,
              ),
              decoration: const InputDecoration(
                labelText: 'Your offer',
                prefixText: r'$ ',
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              [
                if (amount > 0)
                  share == 1
                      ? 'Exactly the asking price'
                      : '${Fmt.percent((share - 1).abs(), decimals: 1)} '
                            '${share < 1 ? 'below' : 'above'} asking',
                if (estimate != null)
                  'estimate ${shortPrice(estimate.low)} to '
                      '${shortPrice(estimate.high)}',
              ].join(' · '),
              style: context.text.bodySmall?.copyWith(
                color: share < 0.9
                    ? context.colors.error
                    : context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            ValueSlider(
              label: 'Deposit',
              value: _deposit,
              text: '${_deposit.round()}% · ${dollars(deposit)}',
              min: 5,
              max: 100,
              divisions: 19,
              onChanged: (v) => setState(() => _deposit = v),
            ),
            if (deposit > market.prefs.profile.savings)
              Text(
                'More than your savings of '
                '${dollars(market.prefs.profile.savings)}.',
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
            const SectionHeader('Move in after'),
            ChoiceChips<int>(
              values: const [30, 45, 60, 90],
              selected: _days,
              labelOf: (d) => '$d days',
              onSelected: (d) => setState(() => _days = d),
            ),
            const SectionHeader('Only if'),
            Card(
              child: Column(
                children: [
                  for (final (i, c) in Condition.values.indexed) ...[
                    if (i > 0) const Divider(indent: 16),
                    CheckboxListTile(
                      title: Text(c.label),
                      value: _conditions.contains(c),
                      onChanged: (on) => setState(
                        () => _conditions = on!
                            ? {..._conditions, c}
                            : ({..._conditions}..remove(c)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Gap.sm),
            Text(
              'Fewer conditions make an offer stronger and riskier for you.',
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Gap.xl),
            TextFormField(
              controller: _message,
              minLines: 3,
              maxLines: 6,
              maxLength: 300,
              decoration: const InputDecoration(
                labelText: 'Message to the seller (optional)',
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
