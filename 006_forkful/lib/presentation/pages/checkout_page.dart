import 'package:forkful/core/core.dart';

import '../../domain/address.dart';
import '../../domain/checkout.dart';
import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/payment_card.dart';
import '../../domain/voucher.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/checkout_pickers.dart';
import '../widgets/option_row.dart';
import '../widgets/price_breakdown.dart';
import 'order_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  bool _pickup = false;
  String? _addressId;
  String? _cardId;
  bool _cash = false;
  DateTime? _slot;
  late int _tip;
  late bool _contactless;
  late bool _cutlery;
  bool _placing = false;

  @override
  void initState() {
    super.initState();
    final preferences = context.read<PreferencesCubit>().state;
    _tip = preferences.tipPercent;
    _contactless = preferences.contactless;
    _cutlery = preferences.cutlery;
  }

  CheckoutDraft _draft(BuildContext context) {
    final addresses = context.watch<CollectionCubit<Address>>().items;
    final cards = context.watch<CollectionCubit<PaymentCard>>().items;
    return CheckoutDraft(
      cart: context.watch<CartCubit>().state,
      address:
          addresses.where((a) => a.id == _addressId).firstOrNull ??
          addresses.where((a) => a.isDefault).firstOrNull ??
          addresses.firstOrNull,
      card:
          cards.where((c) => c.id == _cardId).firstOrNull ??
          cards.where((c) => c.isDefault).firstOrNull ??
          cards.firstOrNull,
      payWithCash: _cash,
      pickup: _pickup,
      scheduledFor: _slot,
      tipPercent: _tip,
      contactless: _contactless,
      cutlery: _cutlery,
    );
  }

  Future<void> _place(CheckoutDraft draft) async {
    final now = Clock.now();
    final problem = draft.problemAt(now);
    if (problem != null) {
      context.toast(problem);
      return;
    }
    final orders = context.read<CollectionCubit<FoodOrder>>();
    final vouchers = context.read<CollectionCubit<Voucher>>();
    final cart = context.read<CartCubit>();
    final navigator = Navigator.of(context);
    final order = draft.toOrder(
      id: newId(),
      number: CheckoutDraft.nextNumber(orders.items),
      now: now,
    );
    setState(() => _placing = true);
    final saved = await orders.add(order);
    if (!mounted) return;
    if (!saved) {
      setState(() => _placing = false);
      return;
    }
    final voucher = draft.cart.voucher;
    if (voucher != null) vouchers.update(voucher.markUsed(now));
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPage(id: order.id)),
      (route) => route.isFirst,
    );
    cart.clear();
  }

  Future<void> _pickTime(CheckoutDraft draft) async {
    final choice = await context.sheet<SlotChoice>(
      (_) => SlotSheet(restaurant: draft.cart.restaurant!, selected: _slot),
    );
    if (choice != null) setState(() => _slot = choice.time);
  }

  Future<void> _pickAddress(CheckoutDraft draft) async {
    final id = await context.sheet<String>(
      (_) => AddressPicker(selectedId: draft.address?.id),
    );
    if (id != null) setState(() => _addressId = id);
  }

  Future<void> _pickPayment(CheckoutDraft draft) async {
    final id = await context.sheet<String>(
      (_) => PaymentPicker(selectedId: _cash ? cashId : draft.card?.id),
    );
    if (id == null) return;
    setState(() {
      _cash = id == cashId;
      if (!_cash) _cardId = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft(context);
    final restaurant = draft.cart.restaurant;
    if (restaurant == null) return const Scaffold();
    final now = Clock.now();
    final quote = draft.quote;
    final problem = draft.problemAt(now);
    final cardExpired = !_cash && (draft.card?.isExpiredAt(now) ?? false);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _placing || problem != null ? null : () => _place(draft),
          child: Text(
            _placing
                ? 'Placing order'
                : problem ?? 'Place order  ·  ${usd(quote.total)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: false,
                icon: Icon(Icons.delivery_dining_rounded),
                label: Text('Delivery'),
              ),
              ButtonSegment(
                value: true,
                icon: Icon(Icons.storefront_rounded),
                label: Text('Pickup'),
              ),
            ],
            selected: {_pickup},
            onSelectionChanged: (v) => setState(() => _pickup = v.first),
          ),
          const SizedBox(height: Gap.lg),
          OptionGroupCard(
            children: [
              if (_pickup)
                OptionRow(
                  icon: Icons.storefront_rounded,
                  title: 'Collect from ${restaurant.name}',
                  subtitle: restaurant.street,
                )
              else
                OptionRow(
                  icon: Icons.place_outlined,
                  title: draft.address?.label ?? 'Add an address',
                  subtitle: draft.address?.oneLine,
                  isError: draft.address == null,
                  onTap: () => _pickAddress(draft),
                ),
              OptionRow(
                icon: Icons.schedule_rounded,
                title: _slot == null
                    ? 'As soon as possible'
                    : '${dayLabel(_slot!)} at ${Fmt.time(_slot!)}',
                subtitle: _slot != null
                    ? 'Scheduled'
                    : restaurant.isOpenAt(now)
                    ? 'About ${draft.minutes} minutes'
                    : opensLabel(restaurant),
                isError: _slot == null && !restaurant.isOpenAt(now),
                onTap: () => _pickTime(draft),
              ),
              OptionRow(
                icon: _cash
                    ? Icons.payments_outlined
                    : Icons.credit_card_rounded,
                title: _cash
                    ? 'Cash'
                    : draft.card?.label ?? 'Add a payment method',
                subtitle: cardExpired
                    ? 'Expired ${draft.card!.expiry}'
                    : _cash
                    ? 'Pay when it arrives'
                    : draft.card?.holder,
                isError: cardExpired || (!_cash && draft.card == null),
                onTap: () => _pickPayment(draft),
              ),
            ],
          ),
          if (!_pickup) ...[
            const SectionHeader('Tip your rider'),
            ChoiceChips<int>(
              values: PreferencesCubit.tipChoices,
              selected: _tip,
              labelOf: (v) => v == 0 ? 'None' : '$v%',
              onSelected: (v) => setState(() => _tip = v),
            ),
          ],
          const SizedBox(height: Gap.md),
          if (!_pickup)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Leave at the door'),
              value: _contactless,
              onChanged: (v) => setState(() => _contactless = v),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Include cutlery'),
            value: _cutlery,
            onChanged: (v) => setState(() => _cutlery = v),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: PriceBreakdown(
              subtotal: quote.subtotal,
              delivery: quote.delivery,
              service: quote.service,
              discount: quote.discount,
              tip: quote.tip,
              total: quote.total,
              pickup: _pickup,
            ),
          ),
        ],
      ),
    );
  }
}
