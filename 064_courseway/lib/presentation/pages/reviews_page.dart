import 'package:courseway/core/core.dart';

import '../../domain/community.dart';
import '../../domain/course.dart';
import '../learn_context.dart';
import '../widgets/review_card.dart';
import 'review_sheet.dart';

/// Rating distribution and all reviews. The learner can add one.
class ReviewsPage extends StatelessWidget {
  const ReviewsPage({super.key, required this.course});

  final Course course;

  @override
  Widget build(BuildContext context) {
    final reviews =
        context
            .watchAll<Review>()
            .where((r) => r.courseId == course.id)
            .toList()
          ..sort((a, b) => b.at.compareTo(a.at));
    final mine = reviews.where((r) => r.author == context.userName).firstOrNull;
    final isOpen = canReview(course, context.watchEnrolment(course.id));
    return Scaffold(
      appBar: AppBar(title: const Text('Reviews')),
      body: reviews.isEmpty
          ? const EmptyState(
              icon: Icons.rate_review_outlined,
              title: 'No reviews yet',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                _Distribution(reviews: reviews),
                const SizedBox(height: 16),
                for (final review in reviews)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ReviewCard(review: review),
                  ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: FilledButton(
          onPressed: isOpen
              ? () => context.sheet<void>(
                  (_) => ReviewSheet(courseId: course.id, review: mine),
                )
              : null,
          child: Text(
            !isOpen
                ? 'Finish half of the lessons to review'
                : mine == null
                ? 'Write a review'
                : 'Edit your review',
          ),
        ),
      ),
    );
  }
}

class _Distribution extends StatelessWidget {
  const _Distribution({required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Row(
      spacing: 20,
      children: [
        Column(
          children: [
            Text(
              averageRating(reviews)!.toStringAsFixed(1),
              style: context.text.displaySmall,
            ),
            RatingStars(averageRating(reviews)!),
            const SizedBox(height: 4),
            Text(
              reviews.length == 1 ? '1 review' : '${reviews.length} reviews',
              style: context.text.bodySmall,
            ),
          ],
        ),
        Expanded(
          child: Column(
            spacing: 6,
            children: [
              for (var stars = 5; stars >= 1; stars--)
                Row(
                  spacing: 8,
                  children: [
                    Text('$stars', style: context.text.labelMedium),
                    Expanded(
                      child: LinearProgressIndicator(
                        value:
                            reviews.where((r) => r.rating == stars).length /
                            reviews.length,
                        minHeight: 7,
                        borderRadius: BorderRadius.circular(7),
                        color: context.colors.tertiary,
                        backgroundColor: context.colors.outlineVariant,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
