import 'package:brewhouse/core/core.dart';

import '../../domain/bag_quote.dart';
import '../../domain/clock.dart';
import '../../domain/drink_config.dart';
import '../../domain/loyalty.dart';
import '../../domain/pickup_order.dart';
import '../../domain/store.dart';
import '../actions.dart';
import '../cubits/bag_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/option_row.dart';
import '../widgets/price_lines.dart';
import 'order_page.dart';
import 'stores_page.dart';
import 'top_up_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  DateTime? _time;
  bool _useReward = false;
  late bool _card = context.read<PreferencesCubit>().state.payWithCard;
  bool _placing = false;

  Future<void> _place(
    List<BagLine> bag,
    Store store,
    BagQuote quote,
    DateTime pickupAt,
  ) async {
    final orders = context.read<CollectionCubit<PickupOrder>>();
    final now = Clock.now();
    final order = PickupOrder(
      id: newId(),
      code: 'B-${319 + orders.items.length}',
      lines: [for (final line in bag) OrderLine.from(line)],
      subtotal: quote.subtotal,
      rewardDiscount: quote.rewardDiscount,
      passDiscount: quote.passDiscount,
      payment: _card ? PaymentMethod.wallet : PaymentMethod.counter,
      storeId: store.id,
      storeName: store.name,
      placedAt: now,
      pickupAt: pickupAt,
      prepMinutes: store.prepMinutes(bag.cups),
    );
    final bagCubit = context.read<BagCubit>();
    final navigator = Navigator.of(context);
    setState(() => _placing = true);
    final saved = await context.placeOrder(order);
    if (!mounted) return;
    if (!saved) {
      setState(() => _placing = false);
      return;
    }
    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPage(id: order.id)),
      (route) => route.isFirst,
    );
    bagCubit.clear();
  }

  @override
  Widget build(BuildContext context) {
    final bag = context.watch<BagCubit>().state;
    final store = context.watchStore();
    if (bag.isEmpty || store == null) return Scaffold(appBar: AppBar());
    final orders = context.watch<CollectionCubit<PickupOrder>>().items;
    final times = store.pickupTimes(Clock.now(), bag.cups);
    final time = times.contains(_time) ? _time : times.firstOrNull;
    final stamps = Loyalty.balance(orders);
    final canRedeem = Loyalty.canRedeem(stamps) && bag.cups > 0;
    final pass = context.watchPass();
    final quote = BagQuote.of(
      bag,
      useReward: _useReward && canRedeem,
      pickupAt: time ?? Clock.now(),
      pass: pass,
      orders: orders,
    );
    final balance = context.watchBalance();
    final short = _card ? quote.total - balance : 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Pickup')),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _placing || time == null || short > 0
              ? null
              : () => _place(bag, store, quote, time),
          child: Text(
            _placing
                ? 'Sending'
                : short > 0
                ? 'Top up ${usd(short)} or pay at the counter'
                : 'Order  ·  ${usd(quote.total)}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
        children: [
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.storefront_rounded,
                title: store.name,
                subtitle: '${store.street}. ${openLabel(store)}',
                onTap: () => context.push<void>(const StoresPage()),
              ),
            ],
          ),
          SectionHeader(
            time == null || dayLabel(time) == 'Today'
                ? 'Pick up at'
                : 'Pick up ${dayLabel(time).toLowerCase()} at',
          ),
          if (times.isEmpty)
            Text(
              'This store is not taking orders. Choose another one.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.error,
              ),
            )
          else
            ChoiceChips<DateTime>(
              values: times,
              selected: time!,
              labelOf: (t) => t == times.first && store.isOpenAt(Clock.now())
                  ? 'Soonest ${Fmt.time(t)}'
                  : Fmt.time(t),
              onSelected: (t) => setState(() => _time = t),
            ),
          const SectionHeader('Pay with'),
          OptionGroupCard(
            children: [
              OptionRow(
                icon: Icons.credit_card_rounded,
                title: 'Brew card',
                subtitle: 'Balance ${usd(balance)}',
                isError: short > 0,
                onTap: () => setState(() => _card = true),
                trailing: short > 0
                    ? TextButton(
                        onPressed: () => context.push<void>(const TopUpPage()),
                        child: const Text('Top up'),
                      )
                    : _Radio(selected: _card),
              ),
              OptionRow(
                icon: Icons.point_of_sale_rounded,
                title: 'At the counter',
                subtitle: 'Cash or card when you collect',
                onTap: () => setState(() => _card = false),
                trailing: _Radio(selected: !_card),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Use my free drink'),
                  subtitle: Text(
                    canRedeem
                        ? 'Takes off your most expensive cup'
                        : '$stamps of ${Loyalty.stampsPerReward} stamps',
                  ),
                  value: _useReward && canRedeem,
                  onChanged: canRedeem
                      ? (v) => setState(() => _useReward = v)
                      : null,
                ),
                if (pass != null) ...[
                  const Divider(indent: 16),
                  ListTile(
                    title: Text(pass.plan.title),
                    subtitle: Text(
                      quote.passDiscount > 0
                          ? 'Covers one cup in this order'
                          : pass.usedOn(time ?? Clock.now(), orders)
                          ? "Today's cup is already used"
                          : 'Nothing in this bag is covered',
                    ),
                    trailing: Icon(
                      quote.passDiscount > 0
                          ? Icons.check_circle_rounded
                          : Icons.remove_circle_outline_rounded,
                      color: quote.passDiscount > 0
                          ? context.colors.primary
                          : context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: Gap.md),
          AppCard(
            child: PriceLines(
              subtotal: quote.subtotal,
              rewardDiscount: quote.rewardDiscount,
              passDiscount: quote.passDiscount,
            ),
          ),
        ],
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Icon(
    selected
        ? Icons.radio_button_checked_rounded
        : Icons.radio_button_off_rounded,
    color: selected ? context.colors.primary : context.colors.onSurfaceVariant,
  );
}
