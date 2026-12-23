import 'package:gadgetry/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/gadget.dart';
import '../cubits/cart_cubit.dart';
import '../service_desk.dart';
import '../widgets/device_art.dart';
import '../widgets/price_history.dart';
import '../widgets/store_widgets.dart';
import '../widgets/trait_bars.dart';
import 'cart_page.dart';
import 'device_page.dart';

class GadgetPage extends StatefulWidget {
  const GadgetPage({super.key, required this.gadgetId});

  final String gadgetId;

  @override
  State<GadgetPage> createState() => _GadgetPageState();
}

class _GadgetPageState extends State<GadgetPage> {
  int _option = 0;

  Configuration? _configuration(Gadget gadget) =>
      gadget.configurations.elementAtOrNull(_option);

  Future<void> _add(Gadget gadget) async {
    final option = _configuration(gadget);
    final isAdded = await context.read<CartCubit>().addLine(
      CartLine(
        id: '${gadget.id}-${option?.label ?? 'standard'}',
        gadgetId: gadget.id,
        name: gadget.name,
        variant: option?.label ?? '',
        unitPrice: gadget.price + (option?.surcharge ?? 0),
      ),
      stock: gadget.stock,
    );
    if (!mounted) return;
    if (!isAdded) {
      context.toast('Your cart already has all we have');
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Added to cart'),
          action: SnackBarAction(
            label: 'View cart',
            onPressed: () {
              if (mounted) context.push<void>(const CartPage());
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final gadget = gadgets.byId(widget.gadgetId);
    if (gadget == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.devices_other_rounded,
          title: 'No longer in the store',
        ),
      );
    }
    final option = _configuration(gadget);
    final price = gadget.price + (option?.surcharge ?? 0);
    final fits = gadgets.items
        .where((g) => g.worksWith.contains(gadget.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(gadget.category),
        actions: [
          if (!gadget.isAccessory) CompareButton(gadget: gadget),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SizedBox(height: 236, child: DeviceStage.of(gadget, padding: 14)),
          const SizedBox(height: Gap.lg),
          Text(gadget.name, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(gadget.summary, style: context.text.bodyLarge),
          if (gadget.isAccessory) _Compatibility(gadget),
          if (gadget.configurations.isNotEmpty) ...[
            const SectionHeader('Configuration'),
            for (final (i, item) in gadget.configurations.indexed)
              ChoiceCard(
                title: item.label,
                detail: item.surcharge == 0
                    ? 'Included'
                    : '+${Fmt.money(item.surcharge, decimals: 0)}',
                trailing: Fmt.money(gadget.price + item.surcharge, decimals: 0),
                isSelected: i == _option,
                onTap: () => setState(() => _option = i),
              ),
          ],
          if (gadget.prices.length > 1) ...[
            const SectionHeader('Price history'),
            PriceHistory(gadget),
          ],
          if (!gadget.isAccessory) ...[
            SectionHeader('Against other ${gadget.category.toLowerCase()}'),
            TraitBars(gadget),
          ],
          const SectionHeader('Specifications'),
          for (final spec in gadget.specs) InfoRow(spec.label, spec.value),
          if (gadget.inTheBox.isNotEmpty)
            InfoRow('In the box', gadget.inTheBox.join(', ')),
          InfoRow('Warranty', '24 months'),
          if (fits.isNotEmpty) ...[
            const SectionHeader('Made to fit'),
            for (final accessory in fits)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AccessoryRow(accessory),
              ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Row(
          spacing: Gap.lg,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Fmt.money(price, decimals: 0),
                  style: context.text.titleLarge,
                ),
                if (price >= StorePolicy.minForInstalments)
                  Text(
                    'or ${Fmt.money(price / 12)} a month',
                    style: context.text.bodySmall,
                  ),
              ],
            ),
            Expanded(
              child: FilledButton(
                onPressed: gadget.stock == 0 ? null : () => _add(gadget),
                child: Text(gadget.stock == 0 ? 'Out of stock' : 'Add to cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact accessory with its price; opens the product.
class AccessoryRow extends StatelessWidget {
  const AccessoryRow(this.accessory, {super.key});

  final Gadget accessory;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(10),
    onTap: () => context.push<void>(GadgetPage(gadgetId: accessory.id)),
    child: Row(
      spacing: Gap.md,
      children: [
        ProductThumb(gadgetId: accessory.id, size: 56),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(accessory.name, style: context.text.titleSmall),
              Text(
                accessory.summary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          Fmt.money(accessory.price, decimals: 0),
          style: context.text.titleSmall,
        ),
      ],
    ),
  );
}

/// Checks an accessory against the customer's own devices.
class _Compatibility extends StatelessWidget {
  const _Compatibility(this.accessory);

  final Gadget accessory;

  @override
  Widget build(BuildContext context) {
    final device = watchDevices(
      context,
    ).where((d) => accessory.worksWith.contains(d.gadgetId)).firstOrNull;
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final names = [
      for (final id in accessory.worksWith) ?gadgets.byId(id)?.name,
    ];
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: AppCard(
        onTap: device == null
            ? null
            : () => context.push<void>(DevicePage(deviceId: device.id)),
        child: Row(
          spacing: Gap.md,
          children: [
            Icon(
              device == null
                  ? Icons.info_outline_rounded
                  : Icons.check_circle_rounded,
              color: device == null
                  ? context.colors.onSurfaceVariant
                  : goodColor(context),
            ),
            Expanded(
              child: Text(
                device == null
                    ? 'Fits ${names.join(', ')}'
                    : 'Fits your ${device.name}',
                style: context.text.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
