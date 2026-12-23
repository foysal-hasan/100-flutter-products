import 'package:solemate/core/core.dart';

import '../../domain/bookmark.dart';
import '../../domain/cart_line.dart';
import '../../domain/cart_summary.dart';
import '../../domain/sneaker.dart';
import '../cubits/cart_cubit.dart';
import '../widgets/cart_tile.dart';
import '../widgets/sneaker_card.dart';
import '../widgets/summary_rows.dart';
import 'catalog_page.dart';
import 'checkout_page.dart';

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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your cart')),
    body: BlocBuilder<CartCubit, CollectionState<CartLine>>(
      builder: (context, state) {
        final lines = state.items;
        if (lines.isEmpty) {
          return EmptyState(
            icon: Icons.shopping_bag_outlined,
            title: 'Your cart is empty',
            message: 'Find a pair you like and pick your size.',
            actionLabel: 'Browse sneakers',
            onAction: () => context.push<void>(const CatalogPage()),
          );
        }
        final now = DateTime.now();
        final shoes = context.watch<CollectionCubit<Sneaker>>();
        final problems = {
          for (final line in lines)
            line.id: ?lineProblem(line, shoes.byId(line.productId), now),
        };
        final summary = CartSummary.of(lines, discountRate: _rate);
        final inCart = {for (final line in lines) line.productId};
        final saved = [
          for (final item in context.watch<CollectionCubit<SavedItem>>().items)
            if (!inCart.contains(item.id)) ?shoes.byId(item.id),
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            _FreeDelivery(summary),
            const SizedBox(height: Gap.md),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: Gap.md),
                child: CartTile(
                  line,
                  problem: problems[line.id],
                  stock:
                      shoes.byId(line.productId)?.availableAt(line.size, now) ??
                      0,
                ),
              ),
            const SizedBox(height: Gap.xs),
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
                          ? '${Fmt.percent(_rate)} off, drops excluded'
                          : 'Try SOLE15',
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
            const SizedBox(height: Gap.lg),
            FilledButton(
              onPressed: problems.isNotEmpty
                  ? null
                  : () => context.push<void>(CheckoutPage(discountRate: _rate)),
              child: Text(
                problems.isEmpty ? 'Checkout' : 'Fix the marked items first',
              ),
            ),
            if (saved.isNotEmpty) ...[
              const SectionHeader('From your saved pairs'),
              SizedBox(
                height: 220,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  itemCount: saved.length,
                  separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
                  itemBuilder: (context, index) =>
                      SizedBox(width: 164, child: SneakerCard(saved[index])),
                ),
              ),
            ],
          ],
        );
      },
    ),
  );
}

class _FreeDelivery extends StatelessWidget {
  const _FreeDelivery(this.summary);

  final CartSummary summary;

  @override
  Widget build(BuildContext context) {
    final missing = summary.untilFreeShipping;
    final spent = summary.subtotal - summary.discount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Gap.sm,
      children: [
        Text(
          missing == 0
              ? 'You have free standard delivery'
              : '${Fmt.money(missing)} more for free delivery',
          style: context.text.titleSmall,
        ),
        LinearProgressIndicator(
          value: missing == 0 ? 1 : spent / (spent + missing),
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          backgroundColor: context.colors.outlineVariant,
        ),
      ],
    );
  }
}
