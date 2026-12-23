import 'package:museo/core/core.dart';

import '../../domain/museum.dart';
import '../guide_context.dart';
import '../pages/artwork_page.dart';
import 'painting.dart';

/// List row with thumbnail, wall number and passport stamp.
class WorkRow extends StatelessWidget {
  const WorkRow(this.work, {super.key, this.trailing, this.onTap});

  final Artwork work;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final seen = context.watchSeen().contains(work.id);
    return InkWell(
      onTap: onTap ?? () => context.push<void>(ArtworkPage(artworkId: work.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(width: 66, height: 74, child: Painting(work)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    work.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleLarge?.copyWith(fontSize: 17),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${work.artist}, ${work.year}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    spacing: 6,
                    children: [
                      Text(
                        'No. ${work.stop}',
                        style: context.text.labelMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (seen)
                        Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: context.colors.tertiary,
                          semanticLabel: 'Seen',
                        ),
                    ],
                  ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// Grid cell of the collection.
class WorkCell extends StatelessWidget {
  const WorkCell(this.work, {super.key});

  final Artwork work;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(ArtworkPage(artworkId: work.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Painting(work)),
        const SizedBox(height: 10),
        Text(
          work.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleLarge?.copyWith(fontSize: 16),
        ),
        Text(
          '${work.artist}, ${work.year}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}
