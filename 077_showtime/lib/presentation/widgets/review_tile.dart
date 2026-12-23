import 'package:showtime/core/core.dart';

import '../../domain/box_office.dart';
import '../cubits/viewer_prefs.dart';

/// One review. Flagged spoilers stay covered until tapped.
class ReviewTile extends StatefulWidget {
  const ReviewTile({super.key, required this.review, this.trailing});

  final Review review;
  final Widget? trailing;

  @override
  State<ReviewTile> createState() => _ReviewTileState();
}

class _ReviewTileState extends State<ReviewTile> {
  bool _isRevealed = false;

  @override
  Widget build(BuildContext context) {
    final review = widget.review;
    final isCovered =
        review.hasSpoilers &&
        !review.isMine &&
        !_isRevealed &&
        context.watch<ViewerPrefsCubit>().state.hideSpoilers;
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(review.author, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.isMine ? 'You' : review.author,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      Fmt.ago(review.createdAt),
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              RatingStars(review.stars.toDouble()),
              ?widget.trailing,
            ],
          ),
          const SizedBox(height: 8),
          if (isCovered)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
              onPressed: () => setState(() => _isRevealed = true),
              icon: const Icon(Icons.visibility_off_outlined, size: 18),
              label: const Text('Contains spoilers. Show anyway'),
            )
          else if (review.text.isNotEmpty)
            Text(review.text, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}
