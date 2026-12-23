import 'package:nestling/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/delivery.dart';
import '../../domain/furniture.dart';
import '../../domain/home_access.dart';
import '../cubits/cart_cubit.dart';
import '../home_desk.dart';
import '../widgets/home_widgets.dart';
import '../widgets/room_scene.dart';
import 'checkout_page.dart';
import 'furniture_page.dart';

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
    final catalog = context.watch<CollectionCubit<Furniture>>();
    final access = context
        .watch<CollectionCubit<HomeAccess>>()
        .items
        .firstOrNull;
    final blocked = {
      for (final line in lines)
        if (catalog.byId(line.furnitureId) case final piece?)
          if (access?.check(piece.parcels) case final check?
              when check.verdict == FitVerdict.blocked)
            line.id: check.reason,
    };
    final slowest = lines.isEmpty
        ? null
        : lines.reduce((a, b) => b.leadDays > a.leadDays ? b : a);
    final quote = Quote.of(lines, discountRate: _rate);
    return Scaffold(
      appBar: AppBar(titleSpacing: 20, title: const Text('Cart')),
      body: lines.isEmpty
          ? EmptyState(
              icon: Icons.shopping_basket_outlined,
              title: 'Nothing here yet',
              message: 'Plan a room and buy everything in it at once.',
              actionLabel: 'Open my rooms',
              onAction: () => Navigator.of(context).canPop()
                  ? context.pop<void>()
                  : AppShell.goTo(context, 1),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.md),
                    child: _CartTile(line, warning: blocked[line.id]),
                  ),
                if (slowest != null && slowest.leadDays > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Gap.lg),
                    child: Text(
                      '${slowest.name} is made for you, which takes '
                      '${slowest.leadDays} days. Everything arrives together.',
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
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
                              : 'Try HOME10',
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
                  subtotal: quote.subtotal,
                  discount: quote.discount,
                  shipping: quote.shipping,
                  service: 0,
                  total: quote.total,
                ),
                const SizedBox(height: Gap.lg),
                FilledButton(
                  onPressed: () =>
                      context.push<void>(CheckoutPage(discountRate: _rate)),
                  child: const Text('Plan delivery'),
                ),
              ],
            ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile(this.line, {this.warning});

  final CartLine line;
  final String? warning;

  Future<void> _remove(BuildContext context) async {
    final cart = context.read<CartCubit>();
    if (!await cart.remove(line.id) || !context.mounted) return;
    showUndo(context, '${line.name} removed', () => cart.add(line));
  }

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(12),
    onTap: () => context.push<void>(
      FurniturePage(furnitureId: line.furnitureId, finish: line.finish),
    ),
    child: Row(
      spacing: Gap.md,
      children: [
        ProductThumb(
          furnitureId: line.furnitureId,
          finish: line.finish,
          size: 92,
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
              Text(
                warning ??
                    '${line.finish}, ${leadLabel(line.leadDays).toLowerCase()}',
                style: context.text.bodySmall?.copyWith(
                  color: warning == null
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
                        Fmt.money(line.total, decimals: 0),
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
  );
}
