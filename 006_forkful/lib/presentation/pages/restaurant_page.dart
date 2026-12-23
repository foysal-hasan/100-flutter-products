import 'package:forkful/core/core.dart';

import '../../domain/cart.dart';
import '../../domain/clock.dart';
import '../../domain/quote.dart';
import '../../domain/restaurant.dart';
import '../actions.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/preferences_cubit.dart';
import '../formatting.dart';
import '../widgets/dish_sheet.dart';
import '../widgets/dish_tile.dart';
import '../widgets/restaurant_card.dart';
import 'cart_page.dart';
import 'restaurant_info_page.dart';

class RestaurantPage extends StatefulWidget {
  const RestaurantPage({super.key, required this.id});

  final String id;

  @override
  State<RestaurantPage> createState() => _RestaurantPageState();
}

class _RestaurantPageState extends State<RestaurantPage> {
  static const _all = 'Full menu';
  static const _popular = 'Popular';

  String _section = _all;
  String _query = '';

  Future<void> _configure(Restaurant restaurant, Dish dish) async {
    final line = await context.sheet<CartLine>(
      (_) => DishSheet(dish: dish, color: Color(restaurant.color)),
    );
    if (line != null && mounted) await context.addToCart(restaurant, line);
  }

  @override
  Widget build(BuildContext context) {
    final restaurant = context.select(
      (CollectionCubit<Restaurant> c) => c.byId(widget.id),
    );
    if (restaurant == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.storefront_outlined,
          title: 'This place has left Forkful',
        ),
      );
    }
    final cart = context.watch<CartCubit>().state;
    final diet = context.select((PreferencesCubit c) => c.state.diet);
    final isHere = cart.restaurant?.id == restaurant.id;
    final q = _query.trim().toLowerCase();
    final dishes = restaurant.menu.where(
      (d) =>
          (q.isEmpty || d.name.toLowerCase().contains(q)) &&
          (_section == _all ||
              (_section == _popular ? d.popular : d.section == _section)),
    );
    final sections = {for (final d in restaurant.menu) d.section};
    return Scaffold(
      appBar: AppBar(
        title: Text(restaurant.name),
        actions: [
          FavouriteButton(restaurant),
          const SizedBox(width: Gap.sm),
        ],
      ),
      bottomNavigationBar: isHere && cart.count > 0
          ? _CartBar(cart: cart)
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          SizedBox(
            height: 170,
            child: RestaurantBanner(restaurant, radius: 24),
          ),
          const SizedBox(height: Gap.md),
          _Facts(restaurant),
          const SizedBox(height: Gap.lg),
          SearchField(
            hint: 'Search this menu',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<String>(
            values: [_all, _popular, ...sections],
            selected: _section,
            onSelected: (v) => setState(() => _section = v),
          ),
          if (dishes.isEmpty)
            EmptyState(
              icon: Icons.no_meals_rounded,
              title: 'No dish matches',
              actionLabel: 'Show full menu',
              onAction: () => setState(() {
                _section = _all;
                _query = '';
              }),
            ),
          for (final section in {for (final d in dishes) d.section}) ...[
            SectionHeader(section, padding: const EdgeInsets.only(top: Gap.xl)),
            for (final dish in dishes.where((d) => d.section == section))
              DishTile(
                dish: dish,
                color: Color(restaurant.color),
                suitsDiet: dish.suits(diet),
                inCart: !isHere
                    ? 0
                    : cart.lines
                          .where((l) => l.dish.id == dish.id)
                          .fold(0, (sum, l) => sum + l.quantity),
                onAdd: dish.soldOut ? null : () => _configure(restaurant, dish),
              ),
          ],
        ],
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts(this.restaurant);

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) {
    final open = restaurant.isOpenAt(Clock.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      onTap: () => context.push<void>(RestaurantInfoPage(id: restaurant.id)),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Gap.sm,
        children: [
          Row(
            children: [
              RatingLabel(restaurant.rating, count: restaurant.ratingCount),
              const SizedBox(width: Gap.sm),
              Expanded(
                child: Text(
                  '${restaurant.cuisine}  ·  '
                  '${priceTierLabel(restaurant.priceTier)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
              ),
              Text(
                'Info and reviews',
                style: context.text.labelMedium?.copyWith(
                  color: context.colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Row(
            children: [
              for (final (value, label) in [
                ('${restaurant.minutes} min', 'Delivery'),
                (usd(restaurant.deliveryFee), 'Fee'),
                (usdWhole(restaurant.minOrder), 'Minimum'),
                (usdWhole(Quote.freeDeliveryFrom), 'Free from'),
              ])
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(value, style: context.text.titleSmall),
                      Text(label, maxLines: 1, style: muted),
                    ],
                  ),
                ),
            ],
          ),
          if (!open)
            Pill(
              '${opensLabel(restaurant)}. You can schedule now',
              icon: Icons.schedule_rounded,
            ),
        ],
      ),
    );
  }
}

class _CartBar extends StatelessWidget {
  const _CartBar({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.fromLTRB(16, 8, 16, 16),
    child: FilledButton(
      onPressed: () => context.push<void>(const CartPage()),
      child: Row(
        children: [
          Text('${cart.count}'),
          const Expanded(child: Text('View cart', textAlign: TextAlign.center)),
          Text(usd(cart.subtotal)),
        ],
      ),
    ),
  );
}
