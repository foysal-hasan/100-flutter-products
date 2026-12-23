import 'package:plantora/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/product.dart';
import '../cubits/cart_cubit.dart';
import '../garden_desk.dart';
import '../widgets/product_thumb.dart';
import '../widgets/summary_rows.dart';
import 'checkout_page.dart';
import 'plant_page.dart';
import 'supply_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final _code = TextEditingController();
  double _rate = 0;
  String? _codeError;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _applyCode() {
    final rate = promoRate(_code.text);
    setState(() {
      _rate = rate ?? 0;
      _codeError = rate == null ? 'This code is not valid' : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lines = context.watch<CartCubit>().items;
    final problems = {
      for (final line in lines)
        line.id: ?lineProblem(
          line,
          lines,
          watchProduct(context, line.productId),
        ),
    };
    final summary = CartSummary.of(lines, discountRate: _rate);
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: const Text('Basket')),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Your basket is empty',
              message: 'Plants ship fresh from the greenhouse.',
              actionLabel: 'Visit the shop',
              onAction: () => Navigator.of(context).canPop()
                  ? context.pop<void>()
                  : AppShell.goTo(context, 2),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _BasketTile(line, problem: problems[line.id]),
                  ),
                if (lines.every((l) => l.isPlant)) const _SoilOffer(),
                const SizedBox(height: Gap.sm),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Gap.sm,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _code,
                        textCapitalization: TextCapitalization.characters,
                        onSubmitted: (_) => _applyCode(),
                        decoration: InputDecoration(
                          hintText: 'Promo code',
                          errorText: _codeError,
                          helperText: _rate > 0
                              ? '${Fmt.percent(_rate)} off'
                              : 'Try GROW10',
                        ),
                      ),
                    ),
                    OutlinedButton(
                      onPressed: _applyCode,
                      child: const Text('Apply'),
                    ),
                  ],
                ),
                const SizedBox(height: Gap.lg),
                SummaryRows(
                  subtotal: summary.subtotal,
                  discount: summary.discount,
                  shipping: summary.shipping,
                  total: summary.total,
                ),
                if (summary.untilFreeShipping > 0) ...[
                  const SizedBox(height: Gap.sm),
                  Text(
                    '${Fmt.money(summary.untilFreeShipping)} more for free '
                    'delivery',
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: problems.isNotEmpty
                      ? null
                      : () => context.push<void>(
                          CheckoutPage(discountRate: _rate),
                        ),
                  child: Text(
                    problems.isEmpty
                        ? 'Choose delivery day'
                        : 'Fix the marked items first',
                  ),
                ),
              ],
            ),
    );
  }
}

class _SoilOffer extends StatelessWidget {
  const _SoilOffer();

  static const _soilId = 'su1';

  @override
  Widget build(BuildContext context) {
    final soil = context.watch<CollectionCubit<Supply>>().byId(_soilId);
    if (soil == null || soil.stock == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        spacing: Gap.md,
        children: [
          Expanded(
            child: Text(
              'Repotting? ${soil.name}, ${Fmt.money(soil.price)}',
              style: context.text.bodyMedium,
            ),
          ),
          TextButton(
            onPressed: () => context.push<void>(SupplyPage(supplyId: soil.id)),
            child: const Text('See it'),
          ),
        ],
      ),
    );
  }
}

class _BasketTile extends StatelessWidget {
  const _BasketTile(this.line, {this.problem});

  final CartLine line;
  final String? problem;

  Future<void> _remove(BuildContext context) async {
    final cart = context.read<CartCubit>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await cart.remove(line.id)) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${line.name} removed'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cart.add(line),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: () => context.push<void>(
      line.isPlant
          ? PlantPage(plantId: line.productId)
          : SupplyPage(supplyId: line.productId),
    ),
    child: Row(
      spacing: Gap.md,
      children: [
        ProductThumb(productId: line.productId, size: 86),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      line.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Remove ${line.name}',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => _remove(context),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
              Text(
                problem ?? line.variant,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: problem == null
                      ? context.colors.onSurfaceVariant
                      : context.colors.error,
                ),
              ),
              const SizedBox(height: Gap.sm),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      Fmt.money(line.total),
                      maxLines: 1,
                      style: context.text.titleMedium,
                    ),
                  ),
                  QuantityStepper(
                    value: line.quantity,
                    max: CartLine.maxQuantity,
                    onChanged: (value) => context.read<CartCubit>().update(
                      line.copyWith(quantity: value),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
