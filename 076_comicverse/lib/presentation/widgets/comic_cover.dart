import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import 'comic_art.dart';
import 'ink.dart';

/// Printed cover of a series, or of one [issue] with its number box.
class ComicCover extends StatelessWidget {
  const ComicCover({
    super.key,
    required this.series,
    this.issue,
    this.isCompact = false,
  });

  final Series series;
  final int? issue;

  /// Drops the masthead for thumbnails.
  final bool isCompact;

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: inkColor, width: isCompact ? 1.5 : 2.5),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        ComicArt(
          color: Color(series.color),
          seed: series.artSeed + (issue ?? 0) * 31,
          genre: series.genre,
        ),
        if (!isCompact)
          Align(
            alignment: Alignment.topCenter,
            child: Container(
              width: double.infinity,
              color: captionYellow,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
              child: Text(
                series.title.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelLarge?.copyWith(
                  color: inkColor,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
        if (issue != null)
          Align(
            alignment: Alignment.bottomLeft,
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              child: Text(
                '#$issue',
                style: context.text.labelMedium?.copyWith(
                  color: inkColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

/// Thumbnail, two lines of text and an optional trailing control.
class IssueRow extends StatelessWidget {
  const IssueRow({
    super.key,
    required this.series,
    required this.issue,
    required this.subtitle,
    this.title,
    this.trailing,
    this.onTap,
    this.pills = const [],
  });

  final Series series;
  final int issue;
  final String? title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final List<Widget> pills;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 46,
            height: 66,
            child: ComicCover(series: series, issue: issue, isCompact: true),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? '${series.title} #$issue',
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
                if (pills.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Wrap(spacing: 6, runSpacing: 4, children: pills),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    ),
  );
}
