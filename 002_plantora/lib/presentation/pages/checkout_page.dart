import 'package:plantora/core/core.dart';

import '../../domain/address.dart';
import '../../domain/care_schedule.dart';
import '../../domain/cart.dart';
import '../../domain/store_policy.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../garden_desk.dart';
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
  final _days = deliveryDays(DateTime.now());
  late DateTime _day = _days.first;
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
    if (!deliveryDays(DateTime.now()).contains(_day)) {
      context.toast('This day just closed. Choose a later one.');
      return;
    }
    setState(() => _isPlacing = true);
    final order = await GardenDesk.of(context).place(
      address: address,
      deliveryDay: _day,
      discountRate: widget.discountRate,
    );
    if (!mounted) return;
    if (order == null) {
      setState(() => _isPlacing = false);
      context.toast('An item changed. Review your basket and try again.');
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
    final lines = context.watch<CartCubit>().items;
    final summary = CartSummary.of(lines, discountRate: widget.discountRate);
    final isCold =
        lines.any((l) => l.isPlant) &&
        seasonOf(
              _day,
              isSouthern: context.watch<PreferencesCubit>().state.isSouthern,
            ) ==
            Season.winter;
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          const SectionHeader(
            'When will you be home?',
            padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
          ),
          SizedBox(
            height: 86,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => _DayTile(
                _days[index],
                isSelected: _days[index] == _day,
                onTap: () => setState(() => _day = _days[index]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isCold
                      ? 'Plants travel one night, never over a weekend. It is '
                            'cold out, so we add a heat pack for free.'
                      : 'Plants travel one night and never over a weekend.',
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
                SectionHeader(
                  'Deliver to',
                  actionLabel: address == null ? null : 'Change',
                  onAction: () => _changeAddress(addresses),
                ),
                AppCard(
                  onTap: () => _changeAddress(addresses),
                  child: Row(
                    spacing: Gap.md,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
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
                                  Text(address.oneLine),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
                const SectionHeader('Payment'),
                Text(
                  'By invoice after delivery. Healthy arrival is guaranteed '
                  'for ${StorePolicy.guarantee.inDays} days.',
                  style: context.text.bodyLarge,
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
                : 'Order for ${Fmt.weekday(_day)}, ${Fmt.money(summary.total)}',
          ),
        ),
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile(this.day, {required this.isSelected, required this.onTap});

  final DateTime day;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? context.colors.onPrimary
        : context.colors.onSurface;
    return SizedBox(
      width: 66,
      child: AppCard(
        color: isSelected ? context.colors.primary : null,
        padding: const EdgeInsets.symmetric(vertical: 12),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              Fmt.pattern('EEE', day),
              style: context.text.labelLarge?.copyWith(color: color),
            ),
            Text(
              '${day.day}',
              style: context.text.titleLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
