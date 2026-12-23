import 'package:solemate/core/core.dart';

import '../../domain/cart_line.dart';
import '../../domain/fit_profile.dart';
import '../../domain/review.dart';
import '../../domain/size_alert.dart';
import '../../domain/sneaker.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../widgets/price_tag.dart';
import '../widgets/review_tile.dart';
import '../widgets/save_button.dart';
import '../widgets/shoe_art.dart';
import '../widgets/size_alert_sheet.dart';
import '../widgets/size_grid.dart';
import 'cart_page.dart';
import 'fit_page.dart';
import 'reviews_page.dart';

class SneakerPage extends StatefulWidget {
  const SneakerPage({super.key, required this.shoeId});

  final String shoeId;

  @override
  State<SneakerPage> createState() => _SneakerPageState();
}

class _SneakerPageState extends State<SneakerPage> {
  int? _size;

  Future<void> _addToCart(Sneaker shoe, int size) async {
    final added = await context.read<CartCubit>().addLine(
      CartLine(
        id: CartLine.idFor(shoe.id, size),
        productId: shoe.id,
        name: shoe.name,
        size: size,
        unitPrice: shoe.price,
      ),
      limit: shoe.availableAt(size, DateTime.now()),
    );
    if (!mounted) return;
    if (!added) {
      context.toast('Your cart already has every pair you can buy');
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

  Future<void> _watchSize(Sneaker shoe, int size) =>
      context.sheet<void>((_) => SizeAlertSheet(shoe: shoe, size: size));

  @override
  Widget build(BuildContext context) {
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(widget.shoeId);
    if (shoe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'This pair has left the shop',
        ),
      );
    }
    final now = DateTime.now();
    final profile = context
        .watch<CollectionCubit<FitProfile>>()
        .items
        .firstOrNull;
    final size = _size;
    final left = size == null ? 0 : shoe.availableAt(size, now);
    return Scaffold(
      appBar: AppBar(
        title: Text(shoe.brand),
        actions: [
          SaveButton(shoe: shoe),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Stage(shoe),
          const SizedBox(height: Gap.xl),
          Text(shoe.name, style: context.text.headlineMedium),
          const SizedBox(height: 4),
          Text(
            '${shoe.category}, ${shoe.colorway}',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.sm),
          PriceTag(shoe, style: context.text.headlineSmall),
          const SizedBox(height: Gap.xl),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Size, ${context.sizes.label}',
                  style: context.text.titleMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => context.push<void>(const FitPage()),
                icon: const Icon(Icons.straighten_rounded, size: 18),
                label: Text(
                  profile == null
                      ? 'Find my size'
                      : 'Yours: ${context.sizes.number(profile.sizeFor(shoe.fit))}',
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.sm),
          SizeGrid(
            available: shoe.sizesAt(now),
            selected: _size,
            recommended: profile?.sizeFor(shoe.fit),
            watched: {
              for (final alert
                  in context.watch<CollectionCubit<SizeAlert>>().items)
                if (alert.sneakerId == shoe.id) alert.size,
            },
            onSelected: (size) => setState(() => _size = size),
            onSoldOut: (size) => _watchSize(shoe, size),
          ),
          const SizedBox(height: Gap.md),
          Text(
            size != null && left <= 3
                ? 'Only $left left in ${context.sizes.format(size)}'
                : '${shoe.fit.label}. Tap a crossed-out size to be told when '
                      'it is back.',
            style: context.text.bodySmall?.copyWith(
              color: size != null && left <= 3
                  ? context.colors.primary
                  : context.colors.onSurfaceVariant,
            ),
          ),
          const SectionHeader('About this pair'),
          Text(shoe.description, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          _Specs(shoe),
          _Reviews(shoe),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: size == null || left == 0
              ? null
              : () => _addToCart(shoe, size),
          child: Text(
            size == null
                ? 'Choose a size'
                : 'Add ${context.sizes.format(size)} to cart',
          ),
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage(this.shoe);

  final Sneaker shoe;

  @override
  Widget build(BuildContext context) {
    final color = Color(shoe.colorValue);
    return Container(
      height: 244,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 0.95,
          colors: [
            color.withValues(alpha: 0.10),
            color.withValues(alpha: 0.30),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: SizedBox(width: 280, child: ShoeArt(shoe, tilt: -0.2)),
    );
  }
}

class _Specs extends StatelessWidget {
  const _Specs(this.shoe);

  final Sneaker shoe;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      spacing: Gap.md,
      children: [
        for (final (label, value) in [
          ('Weight', '${shoe.weightGrams} g'),
          ('Heel to toe drop', '${shoe.dropMm} mm'),
          ('Fit', shoe.fit.label),
          ('Made of', shoe.materials),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Gap.lg,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  label,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(child: Text(value, style: context.text.titleSmall)),
            ],
          ),
      ],
    ),
  );
}

class _Reviews extends StatelessWidget {
  const _Reviews(this.shoe);

  final Sneaker shoe;

  @override
  Widget build(BuildContext context) {
    final reviews = context
        .watch<CollectionCubit<Review>>()
        .items
        .where((r) => r.sneakerId == shoe.id)
        .toList();
    void open() => context.push<void>(ReviewsPage(shoeId: shoe.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          reviews.isEmpty
              ? 'Reviews'
              : 'Reviews, ${ReviewSummary.of(reviews).average} of 5',
          actionLabel: reviews.isEmpty ? 'Write one' : 'All ${reviews.length}',
          onAction: open,
        ),
        if (reviews.isEmpty)
          Text(
            'No one has reviewed this pair yet.',
            style: context.text.bodyMedium,
          )
        else
          ReviewTile(reviews.first, onTap: open),
      ],
    );
  }
}
