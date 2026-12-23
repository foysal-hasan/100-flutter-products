import 'package:clinicly/core/core.dart';

import '../../domain/doctor.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(review.author, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Text(review.author, style: context.text.titleSmall),
              ),
              Text(
                Fmt.dayMonth(review.at),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          RatingStars(review.rating.toDouble()),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(review.text, style: context.text.bodyLarge),
          ],
        ],
      ),
    ),
  );
}
