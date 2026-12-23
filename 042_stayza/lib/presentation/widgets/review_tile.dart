import 'package:stayza/core/core.dart';

import '../../domain/review.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile(this.review, {super.key});

  final Review review;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Row(
          children: [
            Avatar(review.author, size: 38),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(review.author, style: context.text.titleSmall),
                  Text(
                    Fmt.pattern('MMMM y', review.date),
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
        Text(review.text, style: context.text.bodyLarge?.copyWith(height: 1.4)),
        if (review.reply.isNotEmpty)
          Container(
            padding: const EdgeInsets.fromLTRB(12, 2, 0, 2),
            decoration: BoxDecoration(
              border: Border(
                left: BorderSide(color: context.colors.primary, width: 2),
              ),
            ),
            child: Text(
              'Host: ${review.reply}',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    ),
  );
}
