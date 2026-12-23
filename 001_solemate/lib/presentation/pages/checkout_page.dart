import 'package:solemate/core/core.dart';

import '../../domain/address.dart';
import '../../domain/cart_summary.dart';
import '../../domain/store_policy.dart';
import '../cubits/cart_cubit.dart';
import '../order_desk.dart';
import '../widgets/summary_rows.dart';
import 'address_form_page.dart';
import 'addresses_page.dart';
import 'order_placed_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, this.discountRate = 0});

  final double discountRate;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  DeliveryMethod _method = DeliveryMethod.standard;
  String? _addressId;
  bool _isPlacing = false;

  Address? _address(List<Address> addresses) =>
      addresses.where((a) => a.id == _addressId).firstOrNull ??
      preferredAddress(addresses);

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

  Future<void> _place(Address address) async {
    if (_isPlacing) return;
    setState(() => _isPlacing = true);
    final order = await OrderDesk.of(context).place(
      address: address,
      method: _method,
      discountRate: widget.discountRate,
    );
    if (!mounted) return;
    if (order == null) {
      setState(() => _isPlacing = false);
      context.toast('An item changed. Review your cart and try again.');
      return;
    }
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPlacedPage(orderId: order.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final addresses = context.watch<CollectionCubit<Address>>().items;
    final address = _address(addresses);
    final lines = context.watch<CartCubit>().items;
    CartSummary summaryFor(DeliveryMethod method) => CartSummary.of(
      lines,
      discountRate: widget.discountRate,
      method: method,
    );
    final summary = summaryFor(_method);
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          SectionHeader(
            'Deliver to',
            padding: const EdgeInsets.only(top: Gap.md, bottom: Gap.md),
            actionLabel: address == null ? null : 'Change',
            onAction: () => _changeAddress(addresses),
          ),
          AppCard(
            onTap: () => _changeAddress(addresses),
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(
                  address == null
                      ? Icons.add_location_alt_outlined
                      : Icons.location_on_outlined,
                  color: context.colors.primary,
                ),
                Expanded(
                  child: address == null
                      ? const Text('Add a delivery address')
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${address.label}, ${address.recipient}',
                              style: context.text.titleSmall,
                            ),
                            Text(
                              address.oneLine,
                              style: context.text.bodyMedium,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
          const SectionHeader('Delivery'),
          for (final method in DeliveryMethod.values)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.sm),
              child: _MethodTile(
                method,
                fee: summaryFor(method).shipping,
                isSelected: method == _method,
                onTap: () => setState(() => _method = method),
              ),
            ),
          const SectionHeader('Payment'),
          AppCard(
            child: Row(
              spacing: Gap.md,
              children: [
                Icon(Icons.payments_outlined, color: context.colors.primary),
                const Expanded(
                  child: Text(
                    'Pay the courier by card or cash when your pair arrives.',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Gap.xl),
          SummaryRows(
            subtotal: summary.subtotal,
            discount: summary.discount,
            shipping: summary.shipping,
            total: summary.total,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: _isPlacing || address == null || lines.isEmpty
              ? null
              : () => _place(address),
          child: Text(
            _isPlacing
                ? 'Placing order'
                : 'Place order, ${Fmt.money(summary.total)}',
          ),
        ),
      ),
    );
  }
}

class _MethodTile extends StatelessWidget {
  const _MethodTile(
    this.method, {
    required this.fee,
    required this.isSelected,
    required this.onTap,
  });

  final DeliveryMethod method;
  final double fee;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    onTap: onTap,
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(
          isSelected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color: isSelected
              ? context.colors.primary
              : context.colors.onSurfaceVariant,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(method.label, style: context.text.titleSmall),
              Text(method.estimate, style: context.text.bodySmall),
            ],
          ),
        ),
        Text(
          fee == 0 ? 'Free' : Fmt.money(fee),
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}
