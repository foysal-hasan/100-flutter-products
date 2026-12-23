import 'package:courseway/core/core.dart';

import '../../domain/community.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 10,
          children: [
            Avatar(review.author, size: 34),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.author, style: context.text.titleSmall),
                  Text(
                    Fmt.date(review.at),
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            RatingStars(review.rating.toDouble()),
          ],
        ),
        if (review.text.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(review.text, style: context.text.bodyLarge),
        ],
      ],
    ),
  );
}
