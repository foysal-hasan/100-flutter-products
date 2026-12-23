import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../pages/reader_page.dart';
import '../pages/series_page.dart';
import 'comic_cover.dart';
import 'ink.dart';

/// Resumes the most recently opened issue.
class ContinuePanel extends StatelessWidget {
  const ContinuePanel({super.key, required this.library, required this.record});

  final Library library;
  final ReadingRecord record;

  @override
  Widget build(BuildContext context) {
    final series = library.seriesOf(record.ref.seriesId)!;
    return InkPanel(
      padding: EdgeInsets.zero,
      onTap: () => context.push<void>(ReaderPage(ref: record.ref)),
      child: SizedBox(
        height: 196,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 134,
              child: ComicCover(series: series, issue: record.ref.issue),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Continue reading',
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${series.title} #${record.ref.issue}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge,
                    ),
                    Text(
                      series.writer,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                    const Spacer(),
                    LinearProgressIndicator(
                      value: (record.page + 1) / pagesPerIssue,
                      minHeight: 8,
                      backgroundColor: context.colors.outlineVariant,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Page ${record.page + 1} of $pagesPerIssue',
                            style: context.text.bodySmall,
                          ),
                        ),
                        Icon(
                          Icons.play_circle_fill_rounded,
                          size: 36,
                          color: context.colors.primary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Suggests a series when nothing is open.
class StartPanel extends StatelessWidget {
  const StartPanel({super.key, required this.series});

  final Series? series;

  @override
  Widget build(BuildContext context) {
    final series = this.series;
    if (series == null) return const SizedBox.shrink();
    return InkPanel(
      color: captionYellow,
      onTap: () => context.push<void>(SeriesPage(id: series.id)),
      child: Text(
        'Nothing open. Start with ${series.title}?',
        style: context.text.titleMedium?.copyWith(color: inkColor),
      ),
    );
  }
}
