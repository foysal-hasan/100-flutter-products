import 'package:cinelog/core/core.dart';

import '../../domain/viewing.dart';
import '../film_context.dart';
import 'review_text.dart';

/// One of the user's own diary entries, with edit and delete.
class ViewingCard extends StatelessWidget {
  const ViewingCard({
    super.key,
    required this.viewing,
    required this.isRewatch,
    required this.onEdit,
  });

  final Viewing viewing;
  final bool isRewatch;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: AppCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 6, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: RatingStars(viewing.stars, size: 22),
                ),
              ),
              IconButton(
                tooltip: 'Edit entry',
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
              ),
              IconButton(
                tooltip: 'Delete entry',
                onPressed: () =>
                    context.removeWithUndo(viewing, 'Diary entry deleted'),
                icon: const Icon(Icons.delete_outline_rounded, size: 20),
              ),
            ],
          ),
          Text(
            [
              Fmt.date(viewing.on),
              viewing.venue.label,
              if (viewing.companions.isNotEmpty) 'with ${viewing.companions}',
              if (isRewatch) 'rewatch',
            ].join(' · '),
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          if (viewing.review.isNotEmpty) ...[
            const SizedBox(height: Gap.sm),
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: ReviewText(
                viewing.review,
                hasSpoilers: viewing.hasSpoilers,
              ),
            ),
          ],
          if (viewing.tags.isNotEmpty) ...[
            const SizedBox(height: Gap.md),
            Wrap(
              spacing: 6,
              children: [
                for (final tag in viewing.tags)
                  Pill(tag, color: context.colors.onSurfaceVariant),
              ],
            ),
          ],
        ],
      ),
    ),
  );
}
