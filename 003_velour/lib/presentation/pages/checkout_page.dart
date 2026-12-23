import 'package:velour/core/core.dart';

import '../../domain/address.dart';
import '../../domain/bag.dart';
import '../../domain/order.dart';
import '../cubits/bag_cubit.dart';
import '../house_desk.dart';
import '../widgets/house_widgets.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'address_form_page.dart';
import 'addresses_page.dart';
import 'order_placed_page.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key, required this.kind, this.discountRate = 0});

  final OrderKind kind;
  final double discountRate;

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? _addressId;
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

  Future<void> _place(Address address) async {
    if (_isPlacing) return;
    setState(() => _isPlacing = true);
    final order = await HouseDesk.of(context).place(
      kind: widget.kind,
      address: address,
      discountRate: widget.discountRate,
    );
    if (!mounted) return;
    if (order == null) {
      setState(() => _isPlacing = false);
      context.toast('Something in your bag changed. Please review it.');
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
    final address =
        addresses.where((a) => a.id == _addressId).firstOrNull ??
        preferredAddress(addresses);
    final lines = context.watch<BagCubit>().items;
    final summary = BagSummary.of(lines, discountRate: widget.discountRate);
    final isTrial = widget.kind == OrderKind.trial;
    return Scaffold(
      appBar: AppBar(title: Text(isTrial ? 'Trial box' : 'Checkout')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SizedBox(
            height: 96,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: lines.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => ProductThumb(
                garmentId: lines[index].garmentId,
                colour: lines[index].colour,
                width: 76,
                height: 96,
              ),
            ),
          ),
          ChapterTitle(
            'Deliver to',
            actionLabel: address == null ? null : 'Change',
            onAction: () => _changeAddress(addresses),
          ),
          if (address == null)
            OutlinedButton(
              onPressed: () => _changeAddress(addresses),
              child: const Text('Add an address'),
            )
          else ...[
            Text(address.recipient, style: context.text.titleSmall),
            Text(address.oneLine, style: context.text.bodyLarge),
          ],
          ChapterTitle(isTrial ? 'How a trial works' : 'Payment'),
          Text(
            isTrial
                ? 'The box arrives in two days. Keep it for seven, then tell '
                      'us what stays. We collect the rest from your door and '
                      'charge only the pieces you keep. If we do not hear from '
                      'you, everything counts as kept.'
                : 'By invoice, due 14 days after delivery. Pieces that are not '
                      'tailored can come back within the same 14 days.',
            style: context.text.bodyLarge,
          ),
          const SizedBox(height: Gap.xl),
          if (isTrial)
            Text(
              'Value of the box ${Fmt.money(summary.subtotal)}. '
              'Nothing to pay today.',
              style: context.text.titleSmall,
            )
          else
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
                ? 'Sending'
                : isTrial
                ? 'Send me the box'
                : 'Place order, ${Fmt.money(summary.total)}',
          ),
        ),
      ),
    );
  }
}
