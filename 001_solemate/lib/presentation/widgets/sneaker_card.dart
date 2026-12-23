import 'package:solemate/core/core.dart';

import '../../domain/review.dart';
import '../../domain/sneaker.dart';
import '../pages/sneaker_page.dart';
import 'price_tag.dart';
import 'save_button.dart';
import 'shoe_art.dart';

/// Average rating per sneaker id, from the loaded reviews.
Map<String, double> ratingsOf(List<Review> reviews) {
  final byShoe = <String, List<Review>>{};
  for (final review in reviews) {
    byShoe.putIfAbsent(review.sneakerId, () => []).add(review);
  }
  return byShoe.map((id, list) => MapEntry(id, ReviewSummary.of(list).average));
}

class SneakerGrid extends StatelessWidget {
  const SneakerGrid(this.shoes, {super.key});

  final List<Sneaker> shoes;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
    sliver: SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisExtent: 228,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: shoes.length,
      itemBuilder: (context, index) => SneakerCard(shoes[index]),
    ),
  );
}

/// Horizontal rail of cards.
class SneakerRail extends StatelessWidget {
  const SneakerRail(this.shoes, {super.key});

  final List<Sneaker> shoes;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 220,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: shoes.length,
      separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
      itemBuilder: (context, index) =>
          SizedBox(width: 164, child: SneakerCard(shoes[index])),
    ),
  );
}

class SneakerCard extends StatelessWidget {
  const SneakerCard(this.shoe, {super.key});

  final Sneaker shoe;

  @override
  Widget build(BuildContext context) {
    final rating = ReviewSummary.of(
      context.watch<CollectionCubit<Review>>().items.where(
        (r) => r.sneakerId == shoe.id,
      ),
    ).average;
    final isSoldOut = shoe.sizesAt(DateTime.now()).isEmpty;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return AppCard(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(SneakerPage(shoeId: shoe.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ColoredBox(
              color: Color(shoe.colorValue).withValues(alpha: 0.13),
              child: Stack(
                children: [
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 26, 16, 8),
                      child: ShoeArt(shoe, tilt: -0.18),
                    ),
                  ),
                  Positioned(top: 0, right: 0, child: SaveButton(shoe: shoe)),
                  if (isSoldOut || shoe.isReduced)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: _Flag(
                        isSoldOut
                            ? 'Sold out'
                            : '-${Fmt.percent(1 - shoe.price / shoe.previousPrice!)}',
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  shoe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall,
                ),
                Text(
                  '${shoe.brand}, ${shoe.colorway}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: muted,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(child: PriceTag(shoe)),
                    if (rating > 0) ...[
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: Color(0xFFF5A524),
                      ),
                      const SizedBox(width: 2),
                      Text('$rating', style: context.text.labelMedium),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Flag extends StatelessWidget {
  const _Flag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: context.colors.onSurface,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      label,
      style: context.text.labelSmall?.copyWith(
        color: context.colors.surface,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
