import 'package:stayza/core/core.dart';

import '../../domain/listing.dart';
import '../../domain/review.dart';
import '../stay_context.dart';
import '../widgets/review_tile.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.listing});

  final Listing listing;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final _search = TextEditingController();
  int? _stars;
  ReviewSort _sort = ReviewSort.newest;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rating = context.watchRating(widget.listing.id);
    final shown = filterReviews(
      rating.reviews,
      query: _search.text,
      stars: _stars,
      sort: _sort,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          AppCard(
            child: Row(
              children: [
                Column(
                  children: [
                    Text(rating.label, style: context.text.displaySmall),
                    Text(plural(rating.count, 'review')),
                  ],
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    children: [
                      for (var stars = 5; stars >= 1; stars--)
                        _StarBar(
                          stars: stars,
                          count: rating.stars(stars),
                          total: rating.count,
                          isSelected: _stars == stars,
                          onTap: () => setState(
                            () => _stars = _stars == stars ? null : stars,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SearchField(
            controller: _search,
            hint: 'Search reviews',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          ChoiceChips<ReviewSort>(
            values: ReviewSort.values,
            selected: _sort,
            labelOf: (s) => switch (s) {
              ReviewSort.newest => 'Newest',
              ReviewSort.highest => 'Highest',
              ReviewSort.lowest => 'Lowest',
            },
            onSelected: (s) => setState(() => _sort = s),
          ),
          const SizedBox(height: 22),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.rate_review_outlined,
              title: 'No reviews match',
              actionLabel: 'Clear filters',
              onAction: () => setState(() {
                _search.clear();
                _stars = null;
              }),
            ),
          for (final r in shown) ReviewTile(r),
        ],
      ),
    );
  }
}

class _StarBar extends StatelessWidget {
  const _StarBar({
    required this.stars,
    required this.count,
    required this.total,
    required this.isSelected,
    required this.onTap,
  });

  final int stars;
  final int count;
  final int total;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 14,
            child: Text(
              '$stars',
              style: context.text.labelLarge?.copyWith(
                color: isSelected ? context.colors.primary : null,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 6,
              borderRadius: BorderRadius.circular(9),
              color: isSelected
                  ? context.colors.primary
                  : const Color(0xFFF5A524),
              backgroundColor: context.colors.outlineVariant,
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(width: 14, child: Text('$count')),
        ],
      ),
    ),
  );
}
