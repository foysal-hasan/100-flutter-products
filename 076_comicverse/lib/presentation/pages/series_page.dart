import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../widgets/comic_cover.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'creator_page.dart';
import 'issue_page.dart';
import 'reader_page.dart';

enum _IssueFilter { all, unread, owned, missing }

class SeriesPage extends StatefulWidget {
  const SeriesPage({super.key, required this.id});

  final String id;

  @override
  State<SeriesPage> createState() => _SeriesPageState();
}

class _SeriesPageState extends State<SeriesPage> {
  _IssueFilter _filter = _IssueFilter.all;

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final series = library.seriesOf(widget.id);
    if (series == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Series not found',
        ),
      );
    }
    final now = DateTime.now();
    final total = series.issuesOut(now);
    final owned = library.ownedIssues(series.id);
    final next = library.nextUnread(series, now);
    final issues = [
      for (var i = total; i >= 1; i--)
        if (switch (_filter) {
          _IssueFilter.all => true,
          _IssueFilter.unread => !library.isRead(IssueRef(series.id, i)),
          _IssueFilter.owned => owned.contains(i),
          _IssueFilter.missing => !owned.contains(i),
        })
          i,
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(series.publisher),
        actions: [
          IconButton(
            tooltip: series.onPullList
                ? 'Remove from pull list'
                : 'Add to pull list',
            onPressed: () => LibraryActions.of(context).togglePull(series),
            icon: Icon(
              series.onPullList
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          _Header(series: series, library: library),
          const SizedBox(height: 14),
          Text(series.synopsis, style: context.text.bodyLarge),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => context.push<void>(
              ReaderPage(ref: IssueRef(series.id, next ?? 1)),
            ),
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(
              next == null ? 'Read again from #1' : 'Read issue #$next',
            ),
          ),
          const SizedBox(height: 14),
          _NextIssue(series: series, number: total + 1),
          CaptionHeader('$total issues, ${owned.length} owned'),
          ChoiceChips<_IssueFilter>(
            values: _IssueFilter.values,
            selected: _filter,
            labelOf: (f) => '${f.name[0].toUpperCase()}${f.name.substring(1)}',
            onSelected: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 8),
          if (issues.isEmpty)
            EmptyState(
              icon: Icons.done_all_rounded,
              title: 'No ${_filter.name} issues',
              actionLabel: 'Show all issues',
              onAction: () => setState(() => _filter = _IssueFilter.all),
            ),
          for (final issue in issues)
            _IssueTile(library: library, series: series, issue: issue),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.series, required this.library});

  final Series series;
  final Library library;

  @override
  Widget build(BuildContext context) {
    final rating = library.ratingOf(series.id);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 128, height: 188, child: ComicCover(series: series)),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(series.title, style: context.text.headlineSmall),
              const SizedBox(height: 8),
              Pill(series.genre),
              const SizedBox(height: 10),
              _Credit(role: 'Writer', name: series.writer),
              _Credit(role: 'Artist', name: series.artist),
              const SizedBox(height: 4),
              if (rating == null)
                Text(
                  'Not rated yet',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                )
              else
                Row(
                  children: [
                    RatingStars(rating),
                    const SizedBox(width: 6),
                    Text(
                      rating.toStringAsFixed(1),
                      style: context.text.labelLarge,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Credit extends StatelessWidget {
  const _Credit({required this.role, required this.name});

  final String role;
  final String name;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(CreatorPage(name: name)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text.rich(
        TextSpan(
          text: '$role  ',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
          children: [
            TextSpan(
              text: name,
              style: TextStyle(
                color: context.colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  );
}

class _NextIssue extends StatelessWidget {
  const _NextIssue({required this.series, required this.number});

  final Series series;
  final int number;

  @override
  Widget build(BuildContext context) => InkPanel(
    padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
    child: Row(
      children: [
        const Icon(Icons.event_rounded, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            '#$number arrives ${Fmt.weekday(series.releaseDate(number))}',
            style: context.text.titleSmall,
          ),
        ),
        TextButton(
          onPressed: () => LibraryActions.of(context).togglePull(series),
          child: Text(series.onPullList ? 'On pull list' : 'Pull it'),
        ),
      ],
    ),
  );
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({
    required this.library,
    required this.series,
    required this.issue,
  });

  final Library library;
  final Series series;
  final int issue;

  @override
  Widget build(BuildContext context) {
    final ref = IssueRef(series.id, issue);
    final record = library.recordOf(ref);
    final copies = library.copiesOf(ref).length;
    return IssueRow(
      series: series,
      issue: issue,
      title: 'Issue #$issue',
      subtitle: Fmt.date(series.releaseDate(issue)),
      onTap: () => context.push<void>(IssuePage(ref: ref)),
      trailing: IconButton(
        tooltip: 'Read issue $issue',
        onPressed: () => context.push<void>(ReaderPage(ref: ref)),
        icon: const Icon(Icons.play_arrow_rounded),
      ),
      pills: [
        if (series.keyIssues.containsKey(issue))
          const Pill(
            'Key issue',
            icon: Icons.key_rounded,
            color: Color(0xFFB45309),
          ),
        if (record != null)
          Pill(
            record.isFinished ? 'Read' : 'On page ${record.page + 1}',
            color: context.colors.onSurfaceVariant,
          ),
        if (copies > 0)
          Pill(
            copies == 1 ? 'Owned' : '$copies copies',
            color: const Color(0xFF15803D),
          ),
      ],
    );
  }
}
