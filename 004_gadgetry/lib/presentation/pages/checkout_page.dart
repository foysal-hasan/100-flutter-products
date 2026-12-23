import 'package:gadgetry/core/core.dart';

import '../../domain/address.dart';
import '../../domain/cart.dart';
import '../../domain/trade_in.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../service_desk.dart';
import '../widgets/bill.dart';
import '../widgets/store_widgets.dart';
import 'address_form_page.dart';
import 'addresses_page.dart';
import 'order_placed_page.dart';
import 'trade_in_form_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, this.discountRate = 0});

  final double discountRate;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? _addressId;
  String? _tradeInId;
  late int _months = context.read<PreferencesCubit>().state.prefersInstalments
      ? 12
      : 1;
  bool _isPlacing = false;

  Future<void> _changeAddress(List<Address> addresses) async {
    if (addresses.isEmpty) {
      await context.push<void>(const AddressFormPage());
      return;
    }
    final chosen = await context.push<Address>(
      const AddressesPage(isPicker: true),
    );
    if (chosen != null && mounted) setState(() => _addressId = chosen.id);
  }

  Future<void> _place(Address address, TradeIn? tradeIn, int months) async {
    if (_isPlacing) return;
    setState(() => _isPlacing = true);
    final order = await ServiceDesk.of(context).place(
      address: address,
      discountRate: widget.discountRate,
      months: months,
      tradeIn: tradeIn,
    );
    if (!mounted) return;
    if (order == null) {
      setState(() => _isPlacing = false);
      context.toast('Something changed. Review your cart and try again.');
      return;
    }
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPlacedPage(orderId: order.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final addresses = context.watch<CollectionCubit<Address>>().items;
    final address =
        addresses.where((a) => a.id == _addressId).firstOrNull ??
        preferredAddress(addresses);
    final offers = context
        .watch<CollectionCubit<TradeIn>>()
        .items
        .where((t) => t.statusAt(now) == TradeInStatus.ready)
        .toList();
    final offer = offers.where((t) => t.id == _tradeInId).firstOrNull;
    final summary = CartSummary.of(
      context.watch<CartCubit>().items,
      discountRate: widget.discountRate,
      tradeIn: offer?.value ?? 0,
    );
    final canSplit = summary.total >= StorePolicy.minForInstalments;
    final months = canSplit ? _months : 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SectionHeader(
            'Deliver to',
            padding: const EdgeInsets.symmetric(vertical: Gap.md),
            actionLabel: address == null ? null : 'Change',
            onAction: () => _changeAddress(addresses),
          ),
          AppCard(
            onTap: () => _changeAddress(addresses),
            child: address == null
                ? const Text('Add a delivery address')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${address.label}, ${address.recipient}',
                        style: context.text.titleSmall,
                      ),
                      Text(address.oneLine, style: context.text.bodyMedium),
                    ],
                  ),
          ),
          const SectionHeader('Trade-in'),
          for (final item in offers)
            ChoiceCard(
              title: item.name,
              detail:
                  '${item.condition.label}, valid until '
                  '${Fmt.dayMonth(item.validUntil)}',
              trailing: '-${Fmt.money(item.value, decimals: 0)}',
              isSelected: item == offer,
              onTap: () =>
                  setState(() => _tradeInId = item == offer ? null : item.id),
            ),
          if (offers.isEmpty)
            OutlinedButton(
              onPressed: () => context.push<void>(const TradeInFormPage()),
              child: const Text('Get money for an old device'),
            ),
          const SectionHeader('Payment'),
          for (final option in const [1, 6, 12])
            if (option == 1 || canSplit)
              ChoiceCard(
                title: option == 1 ? 'Pay at once' : '$option months',
                detail: option == 1
                    ? 'By invoice, 14 days after delivery'
                    : 'No interest, first payment today',
                trailing: option == 1
                    ? Fmt.money(summary.total)
                    : '${Fmt.money(instalments(summary.total, option, now).last.amount)} / mo',
                isSelected: option == months,
                onTap: () => setState(() => _months = option),
              ),
          if (!canSplit)
            Text(
              'Monthly payments start at '
              '${Fmt.money(StorePolicy.minForInstalments, decimals: 0)}.',
              style: context.text.bodySmall,
            ),
          const SizedBox(height: Gap.lg),
          Bill(
            subtotal: summary.products + summary.shields,
            discount: summary.discount,
            shipping: summary.shipping,
            credit: summary.credit,
            total: summary.total,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'If a price drops within 30 days, we refund the difference.',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: FilledButton(
          onPressed: _isPlacing || address == null
              ? null
              : () => _place(address, offer, months),
          child: Text(
            _isPlacing
                ? 'Placing order'
                : months == 1
                ? 'Place order, ${Fmt.money(summary.total)}'
                : 'Place order, '
                      '${Fmt.money(instalments(summary.total, months, now).first.amount)} today',
          ),
        ),
      ),
    );
  }
}
