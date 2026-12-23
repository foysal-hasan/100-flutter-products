import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/restaurant.dart';
import '../actions.dart';
import '../formatting.dart';
import '../pages/restaurant_page.dart';
import 'food_art.dart';

/// Illustration that represents a cuisine.
String cuisineArt(String? cuisine) => switch (cuisine) {
  'Burgers' => 'burger',
  'Pizza' => 'pizza',
  'Japanese' || 'Asian' => 'ramen',
  'Indian' => 'curry',
  'Healthy' || 'Korean' => 'bowl',
  'Mexican' => 'taco',
  'Breakfast' => 'cake',
  _ => 'plate',
};

class RestaurantBanner extends StatelessWidget {
  const RestaurantBanner(
    this.restaurant, {
    super.key,
    this.radius = 0,
    this.child,
  });

  final Restaurant restaurant;
  final double radius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final arts = {for (final d in restaurant.menu) d.art}.toList();
    return FoodArt(
      arts.first,
      color: Color(restaurant.color),
      radius: radius,
      scale: 0.86,
      sides: arts.length < 3 ? const [] : [arts[1], arts[2]],
      child: child,
    );
  }
}

class FavouriteButton extends StatelessWidget {
  const FavouriteButton(this.restaurant, {super.key});

  final Restaurant restaurant;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: restaurant.favourite ? 'Remove from saved' : 'Save',
    style: IconButton.styleFrom(
      backgroundColor: context.colors.surfaceContainerLow.withValues(
        alpha: 0.92,
      ),
      foregroundColor: restaurant.favourite
          ? context.colors.primary
          : context.colors.onSurface,
    ),
    onPressed: () => context.toggleFavourite(restaurant),
    icon: Icon(
      restaurant.favourite
          ? Icons.favorite_rounded
          : Icons.favorite_border_rounded,
      size: 20,
    ),
  );
}

class RatingLabel extends StatelessWidget {
  const RatingLabel(this.rating, {super.key, this.count});

  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.star_rounded, size: 17, color: Color(0xFFF5A524)),
      const SizedBox(width: 3),
      Text(rating.toStringAsFixed(1), style: context.text.labelLarge),
      if (count != null)
        Text(
          ' (${Fmt.compact(count!)})',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
    ],
  );
}

class RestaurantCard extends StatelessWidget {
  const RestaurantCard(this.restaurant, {super.key, this.matches = const []});

  final Restaurant restaurant;

  /// Dishes that matched the current search.
  final List<Dish> matches;

  @override
  Widget build(BuildContext context) {
    final open = restaurant.isOpenAt(Clock.now());
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(RestaurantPage(id: restaurant.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 132,
            width: double.infinity,
            child: Opacity(
              opacity: open ? 1 : 0.55,
              child: RestaurantBanner(
                restaurant,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!open)
                        _Tag(opensLabel(restaurant), Icons.schedule_rounded)
                      else if (restaurant.deliveryFee < 200)
                        const _Tag('Low delivery fee', Icons.bolt_rounded),
                      const Spacer(),
                      FavouriteButton(restaurant),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        restaurant.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    RatingLabel(
                      restaurant.rating,
                      count: restaurant.ratingCount,
                    ),
                  ],
                ),
                Text(
                  '${restaurant.cuisine}  ·  ${priceTierLabel(restaurant.priceTier)}  ·  '
                  '${restaurant.distanceKm} km',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
                Text(
                  '${restaurant.minutes} min  ·  '
                  '${usd(restaurant.deliveryFee)} delivery',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (matches.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Pill(
                      matches.length == 1
                          ? matches.first.name
                          : '${matches.first.name} and '
                                '${matches.length - 1} more',
                      icon: Icons.restaurant_menu_rounded,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, this.icon);

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(99),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Icon(icon, size: 14, color: context.colors.primary),
        Text(label, style: context.text.labelSmall),
      ],
    ),
  );
}
