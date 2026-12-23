import 'package:forkful/core/core.dart';

import '../../domain/restaurant.dart';
import '../../domain/review.dart';
import '../formatting.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard(this.review, {super.key});

  final Review review;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Row(
          spacing: Gap.md,
          children: [
            Avatar(review.author, size: 38),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.orderId == null
                        ? review.author
                        : '${review.author} (you)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  RatingStars(review.stars.toDouble(), size: 15),
                ],
              ),
            ),
            Text(
              agoLabel(review.createdAt),
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
        if (review.comment.isNotEmpty)
          Text(review.comment, style: context.text.bodyMedium),
        if (review.tags.isNotEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tag in review.tags)
                Pill(
                  tag,
                  color: Review.complaints.contains(tag)
                      ? context.colors.onSurfaceVariant
                      : null,
                ),
            ],
          ),
      ],
    ),
  );
}

/// Overall score with the distribution of written reviews.
class RatingSummary extends StatelessWidget {
  const RatingSummary({
    super.key,
    required this.restaurant,
    required this.reviews,
  });

  final Restaurant restaurant;
  final List<Review> reviews;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Gap.xl,
    children: [
      Column(
        children: [
          Text('${restaurant.rating}', style: context.text.displaySmall),
          RatingStars(restaurant.rating),
          const SizedBox(height: 4),
          Text(
            '${Fmt.number(restaurant.ratingCount)} ratings',
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      Expanded(
        child: Column(
          spacing: 5,
          children: [
            for (var stars = 5; stars >= 1; stars--)
              Row(
                spacing: Gap.sm,
                children: [
                  SizedBox(
                    width: 10,
                    child: Text('$stars', style: context.text.labelSmall),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      minHeight: 7,
                      borderRadius: BorderRadius.circular(9),
                      color: const Color(0xFFF5A524),
                      backgroundColor: context.colors.outlineVariant,
                      value:
                          reviews.where((r) => r.stars == stars).length /
                          reviews.length,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ],
  );
}
