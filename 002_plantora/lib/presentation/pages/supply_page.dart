import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/product.dart';
import '../cubits/cart_cubit.dart';
import '../widgets/product_thumb.dart';
import 'plant_page.dart';

class SupplyPage extends StatefulWidget {
  const SupplyPage({super.key, required this.supplyId});

  final String supplyId;

  @override
  State<SupplyPage> createState() => _SupplyPageState();
}

class _SupplyPageState extends State<SupplyPage> {
  int _quantity = 1;

  Future<void> _add(Supply supply) async {
    final isAdded = await context.read<CartCubit>().addLine(
      CartLine(
        id: '${supply.id}-item',
        productId: supply.id,
        name: supply.name,
        variant: supply.size,
        unitPrice: supply.price,
        isPlant: false,
        quantity: _quantity,
      ),
      stock: supply.stock,
    );
    if (mounted) showAddedToBasket(context, isAdded: isAdded);
  }

  @override
  Widget build(BuildContext context) {
    final supply = context.watch<CollectionCubit<Supply>>().byId(
      widget.supplyId,
    );
    if (supply == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.handyman_outlined,
          title: 'No longer available',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(supply.kind.label)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Container(
            height: 240,
            padding: const EdgeInsets.all(28),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Color(supply.color).withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(32),
            ),
            child: SupplyArt(supply),
          ),
          const SizedBox(height: Gap.xl),
          Text(supply.name, style: context.text.headlineMedium),
          Text(
            '${supply.size}, ${Fmt.money(supply.price)}',
            style: context.text.titleMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.md),
          Text(supply.description, style: context.text.bodyLarge),
          const SectionHeader('How to use it'),
          Text(supply.usage, style: context.text.bodyLarge),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          spacing: Gap.md,
          children: [
            QuantityStepper(
              value: _quantity,
              max: supply.stock.clamp(1, CartLine.maxQuantity),
              onChanged: (value) => setState(() => _quantity = value),
            ),
            Expanded(
              child: FilledButton(
                onPressed: supply.stock == 0 ? null : () => _add(supply),
                child: Text(
                  supply.stock == 0
                      ? 'Sold out'
                      : 'Add, ${Fmt.money(supply.price * _quantity)}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
