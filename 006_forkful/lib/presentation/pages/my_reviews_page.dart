import 'package:forkful/core/core.dart';

import '../../domain/food_order.dart';
import '../../domain/restaurant.dart';
import '../../domain/review.dart';
import '../actions.dart';
import '../widgets/review_card.dart';
import 'restaurant_page.dart';
import 'review_page.dart';

class MyReviewsPage extends StatelessWidget {
  const MyReviewsPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('My reviews')),
    body: CollectionView<Review>(
      builder: (context, all) {
        final mine = all.where((r) => r.orderId != null).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        if (mine.isEmpty) {
          return const EmptyState(
            icon: Icons.rate_review_outlined,
            title: 'No reviews yet',
            message: 'Rate a delivered order from its receipt.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
          itemCount: mine.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.xl),
          itemBuilder: (context, i) => _MyReview(mine[i]),
        );
      },
    ),
  );
}

class _MyReview extends StatelessWidget {
  const _MyReview(this.review);

  final Review review;

  @override
  Widget build(BuildContext context) {
    final restaurant = context.read<CollectionCubit<Restaurant>>().byId(
      review.restaurantId,
    );
    final order = context.read<CollectionCubit<FoodOrder>>().byId(
      review.orderId!,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () =>
                    context.push<void>(RestaurantPage(id: review.restaurantId)),
                child: Text(
                  restaurant?.name ?? 'Closed restaurant',
                  style: context.text.titleMedium,
                ),
              ),
            ),
            if (order != null)
              IconButton(
                tooltip: 'Edit review',
                onPressed: () => context.push<void>(
                  ReviewPage(order: order, existing: review),
                ),
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
            IconButton(
              tooltip: 'Delete review',
              onPressed: () => context.removeWithUndo<Review>(review, 'Review'),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
            ),
          ],
        ),
        ReviewCard(review),
      ],
    );
  }
}
