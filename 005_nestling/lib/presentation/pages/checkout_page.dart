import 'package:nestling/core/core.dart';

import '../../domain/address.dart';
import '../../domain/delivery.dart';
import '../../domain/home_access.dart';
import '../cubits/cart_cubit.dart';
import '../home_desk.dart';
import '../widgets/home_widgets.dart';
import '../widgets/slot_picker.dart';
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
  ServiceLevel _level = ServiceLevel.room;
  DateTime? _day;
  DeliveryWindow? _window;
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

  Future<void> _place(
    Address address,
    DateTime day,
    DeliveryWindow window,
  ) async {
    if (_isPlacing) return;
    setState(() => _isPlacing = true);
    final order = await HomeDesk.of(context).place(
      address: address,
      level: _level,
      day: day,
      window: window,
      discountRate: widget.discountRate,
    );
    if (!mounted) return;
    if (order == null) {
      setState(() {
        _isPlacing = false;
        _window = null;
      });
      context.toast('That window just filled up. Please choose another.');
      return;
    }
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute(builder: (_) => OrderPlacedPage(orderId: order.id)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lines = context.watch<CartCubit>().items;
    if (lines.isEmpty) return Scaffold(appBar: AppBar());
    final addresses = context.watch<CollectionCubit<Address>>().items;
    final address =
        addresses.where((a) => a.id == _addressId).firstOrNull ??
        preferredAddress(addresses);
    final access = context
        .watch<CollectionCubit<HomeAccess>>()
        .items
        .firstOrNull;
    final minutes = totalAssembly(lines);
    final quote = Quote.of(
      lines,
      discountRate: widget.discountRate,
      level: _level,
      access: access,
    );
    final day = _day;
    final window = _window;
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          const SectionHeader('How far should we come?'),
          for (final level in ServiceLevel.values)
            if (level != ServiceLevel.assembly || minutes > 0)
              ChoiceTile(
                title: level.label,
                detail: level == ServiceLevel.assembly
                    ? '${level.detail}, about $minutes minutes'
                    : level.detail,
                trailing: switch (serviceFee(lines, level)) {
                  0 => 'Included',
                  final fee => '+${Fmt.money(fee, decimals: 0)}',
                },
                isSelected: level == _level,
                onTap: () => setState(() {
                  _level = level;
                  _window = null;
                }),
              ),
          const SectionHeader('When are you home?'),
          SlotPicker(
            leadDays: lines.fold(
              0,
              (most, l) => l.leadDays > most ? l.leadDays : most,
            ),
            assemblyMinutes: _level == ServiceLevel.assembly ? minutes : 0,
            day: day,
            window: window,
            onChanged: (day, window) => setState(() {
              _day = day;
              _window = window;
            }),
          ),
          SectionHeader(
            'Where to?',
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
          const SizedBox(height: Gap.xl),
          Bill(
            subtotal: quote.subtotal,
            discount: quote.discount,
            shipping: quote.shipping,
            service: quote.service,
            carrying: quote.carrying,
            total: quote.total,
          ),
          const SizedBox(height: Gap.sm),
          Text(
            'You pay by invoice after delivery. Change the date for free until '
            '48 hours before we come.',
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed:
              _isPlacing || address == null || day == null || window == null
              ? null
              : () => _place(address, day, window),
          child: Text(
            _isPlacing
                ? 'Placing order'
                : window == null
                ? 'Choose a time'
                : 'Order, ${Fmt.money(quote.total)}',
          ),
        ),
      ),
    );
  }
}
