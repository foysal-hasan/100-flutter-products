import 'package:artfolio/core/core.dart';

import '../../domain/gallery.dart';
import '../cubits/gallery_prefs.dart';
import '../pages/artwork_page.dart';
import 'art_canvas.dart';

/// Staggered columns of works for use inside a scrolling page.
class ArtWall extends StatelessWidget {
  const ArtWall({super.key, required this.gallery, required this.works});

  final Gallery gallery;
  final List<Artwork> works;

  static const _shapes = [0.72, 0.9, 1.0, 0.8, 0.85];

  @override
  Widget build(BuildContext context) {
    final columns = context.watch<GalleryPrefsCubit>().state.columns;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: columns == 3 ? 10 : 16,
      children: [
        for (var column = 0; column < columns; column++)
          Expanded(
            child: Column(
              children: [
                if (column.isOdd) const SizedBox(height: 30),
                for (final (i, work) in works.indexed)
                  if (i % columns == column)
                    ArtFrame(
                      gallery: gallery,
                      work: work,
                      aspectRatio: columns == 1
                          ? 0.95
                          : _shapes[(i ~/ columns + column * 2) %
                                _shapes.length],
                    ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A work with its title and artist, opening the detail page.
class ArtFrame extends StatelessWidget {
  const ArtFrame({
    super.key,
    required this.gallery,
    required this.work,
    required this.aspectRatio,
  });

  final Gallery gallery;
  final Artwork work;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Semantics(
      button: true,
      label: '${work.title} by ${gallery.artistName(work.artistId)}',
      child: InkWell(
        onTap: () => context.push<void>(ArtworkPage(id: work.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: aspectRatio,
              child: ArtCanvas(work.recipe),
            ),
            if (context.watch<GalleryPrefsCubit>().state.showLabels) ...[
              const SizedBox(height: 8),
              Text(
                work.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
              Text(
                work.isDraft ? 'Draft' : gallery.artistName(work.artistId),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Small square thumbnail with one or two lines of text.
class ArtRow extends StatelessWidget {
  const ArtRow({
    super.key,
    required this.work,
    required this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final Artwork work;
  final String subtitle;
  final String? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap ?? () => context.push<void>(ArtworkPage(id: work.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          if (leading != null)
            SizedBox(
              width: 30,
              child: Text(leading!, style: context.text.titleMedium),
            ),
          SizedBox(width: 60, height: 70, child: ArtCanvas(work.recipe)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  work.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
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
