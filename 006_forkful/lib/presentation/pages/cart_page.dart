import 'package:forkful/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/clock.dart';
import '../../domain/quote.dart';
import '../cubits/cart_cubit.dart';
import '../formatting.dart';
import '../widgets/cart_line_tile.dart';
import '../widgets/option_row.dart';
import '../widgets/price_breakdown.dart';
import 'checkout_page.dart';
import 'offers_page.dart';
import 'restaurant_page.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  void _clear(BuildContext context, Cart cart) {
    final cubit = context.read<CartCubit>()..clear();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Cart emptied'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => cubit.restore(cart),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartCubit>().state;
    final restaurant = cart.restaurant;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your cart'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Empty cart',
              onPressed: () => _clear(context, cart),
              icon: const Icon(Icons.delete_outline_rounded),
            ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: FilledButton(
                onPressed: cart.shortfall > 0
                    ? null
                    : () => context.push<void>(const CheckoutPage()),
                child: Text(
                  cart.shortfall > 0
                      ? 'Add ${usd(cart.shortfall)} to reach the minimum'
                      : 'Go to checkout',
                ),
              ),
            ),
      body: restaurant == null
          ? const EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Your cart is empty',
              message: 'Add a dish from any restaurant to get started.',
            )
          : _CartBody(cart: cart),
    );
  }
}

class _CartBody extends StatelessWidget {
  const _CartBody({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) {
    final restaurant = cart.restaurant!;
    final quote = Quote.of(cart);
    final voucherProblem = cart.voucher?.problemFor(cart, Clock.now());
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        SectionHeader(
          restaurant.name,
          actionLabel: 'Add more',
          onAction: () => context.push<void>(RestaurantPage(id: restaurant.id)),
          padding: const EdgeInsets.only(bottom: Gap.sm),
        ),
        _FreeDeliveryMeter(quote: quote),
        const SizedBox(height: Gap.md),
        Card(
          child: Column(
            children: [
              for (final (i, line) in cart.lines.indexed) ...[
                if (i > 0) const Divider(indent: 14, endIndent: 14),
                CartLineTile(line: line, restaurant: restaurant),
              ],
            ],
          ),
        ),
        const SizedBox(height: Gap.md),
        OptionGroupCard(
          children: [
            OptionRow(
              icon: Icons.local_offer_outlined,
              title: cart.voucher == null
                  ? 'Add an offer'
                  : '${cart.voucher!.code} applied',
              subtitle: voucherProblem ?? cart.voucher?.title,
              isError: voucherProblem != null,
              onTap: () => context.push<void>(const OffersPage()),
              trailing: cart.voucher == null
                  ? null
                  : IconButton(
                      tooltip: 'Remove offer',
                      onPressed: () =>
                          context.read<CartCubit>().applyVoucher(null),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
            ),
          ],
        ),
        const SizedBox(height: Gap.md),
        AppCard(
          child: PriceBreakdown(
            subtotal: quote.subtotal,
            delivery: quote.delivery,
            service: quote.service,
            discount: voucherProblem == null ? quote.discount : 0,
            tip: 0,
            total: quote.total + (voucherProblem == null ? 0 : quote.discount),
          ),
        ),
      ],
    );
  }
}

class _FreeDeliveryMeter extends StatelessWidget {
  const _FreeDeliveryMeter({required this.quote});

  final Quote quote;

  @override
  Widget build(BuildContext context) {
    final reached = quote.toFreeDelivery == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          reached
              ? 'You have free delivery'
              : '${usd(quote.toFreeDelivery)} away from free delivery',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        LinearProgressIndicator(
          minHeight: 7,
          borderRadius: BorderRadius.circular(9),
          color: context.colors.tertiary,
          backgroundColor: context.colors.outlineVariant,
          value: (quote.subtotal / Quote.freeDeliveryFrom).clamp(0.0, 1.0),
        ),
      ],
    );
  }
}
