import 'package:forkful/core/core.dart';

import '../../domain/clock.dart';
import '../../domain/food_order.dart';
import '../../domain/restaurant.dart';
import '../../domain/restaurant_filter.dart';
import '../widgets/filter_bar.dart';
import '../widgets/food_art.dart';
import '../widgets/home_header.dart';
import '../widgets/home_promos.dart';
import '../widgets/restaurant_card.dart';
import 'search_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  RestaurantFilter _filter = const RestaurantFilter();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: CollectionView<Restaurant>(
        builder: (context, items) {
          final now = Clock.now();
          final cuisines = <String?>[
            null,
            ...{for (final r in items) r.cuisine},
          ];
          final visible = _filter.apply(items, now);
          final open = visible.where((r) => r.isOpenAt(now)).length;
          return ListView(
            padding: const EdgeInsets.only(bottom: Gap.xl),
            children: [
              const HomeHeader(),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                child: _SearchButton(
                  onTap: () => context.push<void>(const SearchPage()),
                ),
              ),
              const ActiveOrderBanner(),
              SizedBox(
                height: 116,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  itemCount: cuisines.length,
                  separatorBuilder: (_, _) => const SizedBox(width: Gap.sm),
                  itemBuilder: (_, i) => _CuisineBubble(
                    cuisine: cuisines[i],
                    selected: cuisines[i] == _filter.cuisine,
                    onTap: () => setState(
                      () => _filter = _filter.copyWith(
                        cuisine: () => cuisines[i],
                      ),
                    ),
                  ),
                ),
              ),
              const OfferBanner(),
              if (_filter == const RestaurantFilter())
                CollectionView<FoodOrder>(
                  empty: const SizedBox.shrink(),
                  builder: (_, orders) => OrderAgainStrip(orders: orders),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SectionHeader(
                  _filter.cuisine == null
                      ? '$open places open now'
                      : '${_filter.cuisine} near you',
                ),
              ),
              FilterBar(
                filter: _filter,
                onChanged: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: Gap.md),
              if (visible.isEmpty)
                EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Nothing fits those filters',
                  message: 'Loosen one or two and try again.',
                  actionLabel: 'Clear filters',
                  onAction: () =>
                      setState(() => _filter = const RestaurantFilter()),
                ),
              for (final r in visible)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: RestaurantCard(r),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      spacing: Gap.md,
      children: [
        Icon(Icons.search_rounded, color: context.colors.primary),
        Expanded(
          child: Text(
            'Restaurants, dishes, cuisines',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

class _CuisineBubble extends StatelessWidget {
  const _CuisineBubble({
    required this.cuisine,
    required this.selected,
    required this.onTap,
  });

  /// Null means every cuisine.
  final String? cuisine;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: SizedBox(
        width: 74,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 66,
              height: 66,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  width: 2,
                  color: selected ? context.colors.primary : Colors.transparent,
                ),
              ),
              child: FoodArt(
                cuisineArt(cuisine),
                color: selected
                    ? context.colors.primary
                    : context.colors.tertiary,
                radius: 99,
                scale: 0.72,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              cuisine ?? 'All',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? context.colors.primary : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
