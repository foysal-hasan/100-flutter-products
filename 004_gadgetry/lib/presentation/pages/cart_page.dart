import 'package:gadgetry/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/gadget.dart';
import '../cubits/cart_cubit.dart';
import '../service_desk.dart';
import '../widgets/bill.dart';
import '../widgets/device_art.dart';
import 'checkout_page.dart';
import 'gadget_page.dart';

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
    final gadgets = context.watch<CollectionCubit<Gadget>>();
    final problems = {
      for (final line in lines)
        line.id: ?lineProblem(line, lines, gadgets.byId(line.gadgetId)),
    };
    final summary = CartSummary.of(lines, discountRate: _rate);
    final inCart = {for (final line in lines) line.gadgetId};
    final extra = gadgets.items
        .where(
          (g) =>
              !inCart.contains(g.id) &&
              g.worksWith.any(inCart.contains) &&
              g.stock > 0,
        )
        .take(2)
        .toList();
    return Scaffold(
      appBar: AppBar(titleSpacing: 16, title: const Text('Cart')),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Not sure yet? Compare up to three devices first.',
              actionLabel: 'Go to store',
              onAction: () => Navigator.of(context).canPop()
                  ? context.pop<void>()
                  : AppShell.goTo(context, 0),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _CartTile(
                      line,
                      problem: problems[line.id],
                      canShield:
                          gadgets.byId(line.gadgetId)?.isAccessory == false,
                    ),
                  ),
                if (extra.isNotEmpty)
                  const SectionHeader('Fits what you chose'),
                for (final accessory in extra)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AccessoryRow(accessory),
                  ),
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
                              ? '${Fmt.percent(_rate)} off products'
                              : 'Try BYTE5',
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
                Bill(
                  subtotal: summary.products + summary.shields,
                  discount: summary.discount,
                  shipping: summary.shipping,
                  credit: 0,
                  total: summary.total,
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: problems.isNotEmpty
                      ? null
                      : () => context.push<void>(
                          CheckoutPage(discountRate: _rate),
                        ),
                  child: Text(
                    problems.isEmpty
                        ? 'Checkout'
                        : 'Fix the marked items first',
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile(this.line, {required this.problem, required this.canShield});

  final CartLine line;
  final String? problem;
  final bool canShield;

  Future<void> _remove(BuildContext context) async {
    final cart = context.read<CartCubit>();
    if (!await cart.remove(line.id) || !context.mounted) return;
    showUndo(context, '${line.name} removed', () => cart.add(line));
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Gap.md,
          children: [
            InkWell(
              onTap: () =>
                  context.push<void>(GadgetPage(gadgetId: line.gadgetId)),
              child: ProductThumb(gadgetId: line.gadgetId, size: 84),
            ),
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
                  if (problem != null || line.variant.isNotEmpty)
                    Text(
                      problem ?? line.variant,
                      style: context.text.bodySmall?.copyWith(
                        color: problem == null
                            ? context.colors.onSurfaceVariant
                            : context.colors.error,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            Fmt.money(line.unitPrice * line.quantity),
                            style: context.text.titleMedium,
                          ),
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
        if (canShield) ...[
          const Divider(height: 20),
          InkWell(
            onTap: () => context.read<CartCubit>().update(
              line.copyWith(hasShield: !line.hasShield),
            ),
            child: Row(
              spacing: 10,
              children: [
                Icon(
                  line.hasShield
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  color: line.hasShield ? context.colors.primary : null,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Shield plan', style: context.text.titleSmall),
                      Text(
                        'Three years, drops and spills included',
                        style: context.text.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  Fmt.money(
                    StorePolicy.shieldFee(line.unitPrice) * line.quantity,
                    decimals: 0,
                  ),
                  style: context.text.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}
