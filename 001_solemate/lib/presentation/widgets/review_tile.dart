import 'package:solemate/core/core.dart';

import '../../domain/review.dart';
import '../cubits/preferences_cubit.dart';

class ReviewTile extends StatelessWidget {
  const ReviewTile(this.review, {super.key, this.onTap, this.trailing});

  final Review review;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          spacing: 10,
          children: [
            Avatar(review.author, size: 36),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    review.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall,
                  ),
                  RatingStars(review.rating.toDouble(), size: 15),
                ],
              ),
            ),
            trailing ??
                Text(
                  Fmt.dayMonth(review.createdAt),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
          ],
        ),
        const SizedBox(height: Gap.md),
        Text(review.body, style: context.text.bodyMedium),
        const SizedBox(height: Gap.sm),
        Text(
          '${review.fit.label}, wears ${context.sizes.format(review.size)}',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
