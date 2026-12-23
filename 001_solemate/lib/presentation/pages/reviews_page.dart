import 'package:solemate/core/core.dart';

import '../../domain/order.dart';
import '../../domain/review.dart';
import '../../domain/sneaker.dart';
import '../widgets/review_tile.dart';
import 'review_form_page.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key, required this.shoeId});

  final String shoeId;

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  int _stars = 0;

  Future<void> _delete(Review review) async {
    final reviews = context.read<CollectionCubit<Review>>();
    if (!await reviews.remove(review.id) || !mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Review deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => reviews.add(review),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final shoe = context.watch<CollectionCubit<Sneaker>>().byId(widget.shoeId);
    final userId = context.select((AccountCubit c) => c.state.user?.id);
    final all =
        context
            .watch<CollectionCubit<Review>>()
            .items
            .where((r) => r.sneakerId == widget.shoeId)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final mine = all.where((r) => r.authorId == userId).firstOrNull;
    final size = ownedSize(
      context.watch<CollectionCubit<Order>>().items,
      widget.shoeId,
      DateTime.now(),
    );
    final summary = ReviewSummary.of(all);
    final shown = _stars == 0
        ? all
        : all.where((r) => r.rating == _stars).toList();
    return Scaffold(
      appBar: AppBar(title: Text(shoe?.name ?? 'Reviews')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _Summary(
            summary,
            selected: _stars,
            onSelected: (stars) =>
                setState(() => _stars = _stars == stars ? 0 : stars),
          ),
          const SizedBox(height: Gap.lg),
          for (final review in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: ReviewTile(
                review,
                trailing: review.authorId == userId
                    ? PopupMenuButton<VoidCallback>(
                        tooltip: 'Manage your review',
                        onSelected: (action) => action(),
                        itemBuilder: (_) => [
                          PopupMenuItem(
                            value: () => context.push<void>(
                              ReviewFormPage(
                                shoeId: widget.shoeId,
                                size: review.size,
                                existing: review,
                              ),
                            ),
                            child: const Text('Edit'),
                          ),
                          PopupMenuItem(
                            value: () => _delete(review),
                            child: const Text('Delete'),
                          ),
                        ],
                      )
                    : null,
              ),
            ),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.rate_review_outlined,
              title: _stars == 0 ? 'No reviews yet' : 'No $_stars star reviews',
              actionLabel: _stars == 0 ? null : 'Show all',
              onAction: () => setState(() => _stars = 0),
            ),
        ],
      ),
      bottomNavigationBar: mine != null
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: size == null
                  ? Text(
                      'You can review this pair once it has been delivered.',
                      textAlign: TextAlign.center,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    )
                  : FilledButton(
                      onPressed: () => context.push<void>(
                        ReviewFormPage(shoeId: widget.shoeId, size: size),
                      ),
                      child: const Text('Write a review'),
                    ),
            ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary(
    this.summary, {
    required this.selected,
    required this.onSelected,
  });

  final ReviewSummary summary;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: Gap.xl,
      children: [
        Column(
          children: [
            Text('${summary.average}', style: context.text.displaySmall),
            RatingStars(summary.average),
            const SizedBox(height: 6),
            Text(
              '${summary.count} ${summary.count == 1 ? 'review' : 'reviews'}',
              style: context.text.bodySmall,
            ),
            if (summary.fit != null)
              Text(summary.fit!.label, style: context.text.labelMedium),
          ],
        ),
        Expanded(
          child: Column(
            children: [
              for (final MapEntry(key: star, value: count)
                  in summary.byStars.entries)
                InkWell(
                  onTap: () => onSelected(star),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                      horizontal: 4,
                    ),
                    child: Row(
                      spacing: Gap.sm,
                      children: [
                        SizedBox(
                          width: 12,
                          child: Text(
                            '$star',
                            style: context.text.labelMedium?.copyWith(
                              fontWeight: star == selected
                                  ? FontWeight.w800
                                  : null,
                            ),
                          ),
                        ),
                        Expanded(
                          child: LinearProgressIndicator(
                            value: summary.count == 0
                                ? 0
                                : count / summary.count,
                            minHeight: 7,
                            borderRadius: BorderRadius.circular(7),
                            color: selected == 0 || selected == star
                                ? const Color(0xFFF5A524)
                                : const Color(0x55F5A524),
                            backgroundColor: context.colors.outlineVariant,
                          ),
                        ),
                        SizedBox(
                          width: 14,
                          child: Text(
                            '$count',
                            textAlign: TextAlign.end,
                            style: context.text.labelMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
