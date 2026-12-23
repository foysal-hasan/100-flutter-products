import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../cubits/reader_prefs.dart';
import '../widgets/comic_cover.dart';
import '../widgets/copy_tile.dart';
import '../widgets/ink.dart';
import '../widgets/library_view.dart';
import 'copy_form_page.dart';
import 'reader_page.dart';
import 'series_page.dart';

class IssuePage extends StatelessWidget {
  const IssuePage({super.key, required this.ref});

  final IssueRef ref;

  void _toggleRead(BuildContext context, ReadingRecord? record) {
    final actions = LibraryActions.of(context);
    if (record?.isFinished ?? false) {
      actions.markUnread(ref);
      context.undoable(
        'Marked as unread',
        () => actions.restoreRecord(record!),
      );
    } else {
      actions.markRead(ref);
      context.toast('Marked as read');
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final series = library.seriesOf(ref.seriesId);
    if (series == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Issue not found',
        ),
      );
    }
    final record = library.recordOf(ref);
    final copies = library.copiesOf(ref);
    final isOut = library.isPublished(ref, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text('Issue #${ref.issue}'),
        actions: [
          IconButton(
            tooltip: 'Add to a list',
            onPressed: () =>
                context.sheet<void>((_) => _ListPicker(issue: ref)),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 12, 28),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 132,
                height: 196,
                child: ComicCover(series: series, issue: ref.issue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () =>
                          context.push<void>(SeriesPage(id: series.id)),
                      child: Text(
                        series.title,
                        style: context.text.titleLarge?.copyWith(
                          color: context.colors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(Fmt.date(series.releaseDate(ref.issue))),
                    Text('Cover price ${Fmt.money(series.priceCents / 100)}'),
                    const SizedBox(height: 10),
                    if (record?.isFinished ?? false) ...[
                      Text(
                        'Finished ${Fmt.date(record!.finishedAt!)}',
                        style: context.text.bodySmall,
                      ),
                      const SizedBox(height: 6),
                      RatingStars(
                        record.rating.toDouble(),
                        size: 26,
                        onChanged: (stars) => LibraryActions.of(
                          context,
                        ).review(ref, stars, record.note),
                      ),
                    ] else
                      Pill(
                        !isOut
                            ? 'Not out yet'
                            : record == null
                            ? 'Unread'
                            : 'On page ${record.page + 1} of $pagesPerIssue',
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: isOut
                      ? () => context.push<void>(ReaderPage(ref: ref))
                      : null,
                  child: Text(
                    record == null || record.isFinished ? 'Read' : 'Continue',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: isOut ? () => _toggleRead(context, record) : null,
                  child: Text(
                    record?.isFinished ?? false ? 'Mark unread' : 'Mark read',
                  ),
                ),
              ),
            ],
          ),
          if (record != null && record.note.isNotEmpty) ...[
            const SizedBox(height: 14),
            InkPanel(child: Text(record.note)),
          ],
          if (series.keyIssues[ref.issue] case final reason?)
            _KeyNote(reason: reason, isRead: record?.isFinished ?? false),
          CaptionHeader(
            'Your copies',
            actionLabel: isOut ? 'Add copy' : null,
            onAction: () => context.push<void>(CopyFormPage(issue: ref)),
          ),
          if (copies.isEmpty)
            Text(
              isOut
                  ? 'You do not own this issue. Add a copy to track its value.'
                  : 'Copies can be added once the issue is out.',
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          for (final copy in copies) CopyTile(library: library, copy: copy),
          const CaptionHeader('Price guide'),
          _PriceGuide(series: series, issue: ref.issue, copies: copies),
        ],
      ),
    );
  }
}

class _KeyNote extends StatelessWidget {
  const _KeyNote({required this.reason, required this.isRead});

  final String reason;
  final bool isRead;

  @override
  Widget build(BuildContext context) {
    final isHidden =
        context.watch<ReaderPrefsCubit>().state.hideSpoilers && !isRead;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: InkPanel(
        color: captionYellow,
        child: Row(
          children: [
            const Icon(Icons.key_rounded, color: inkColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isHidden
                    ? 'Key issue. The reason stays hidden until you read it.'
                    : 'Key issue: $reason',
                style: context.text.titleSmall?.copyWith(color: inkColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PriceGuide extends StatelessWidget {
  const _PriceGuide({
    required this.series,
    required this.issue,
    required this.copies,
  });

  final Series series;
  final int issue;
  final List<Copy> copies;

  @override
  Widget build(BuildContext context) {
    final top = guideValueCents(series, issue, Grade.values.first);
    return InkPanel(
      child: Column(
        spacing: 10,
        children: [
          for (final grade in Grade.values)
            Row(
              children: [
                SizedBox(
                  width: 74,
                  child: Text(
                    grade.label,
                    style: context.text.labelLarge?.copyWith(
                      color: copies.any((c) => c.grade == grade)
                          ? context.colors.primary
                          : null,
                    ),
                  ),
                ),
                Expanded(
                  child: LinearProgressIndicator(
                    value: guideValueCents(series, issue, grade) / top,
                    minHeight: 8,
                    color: copies.any((c) => c.grade == grade)
                        ? context.colors.primary
                        : context.colors.onSurfaceVariant,
                    backgroundColor: context.colors.outlineVariant,
                  ),
                ),
                SizedBox(
                  width: 72,
                  child: Text(
                    Fmt.money(guideValueCents(series, issue, grade) / 100),
                    textAlign: TextAlign.end,
                    style: context.text.labelLarge,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _ListPicker extends StatelessWidget {
  const _ListPicker({required this.issue});

  final IssueRef issue;

  @override
  Widget build(BuildContext context) {
    final lists = context.watchLibrary().lists;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add to a list', style: context.text.titleLarge),
        const SizedBox(height: 8),
        if (lists.isEmpty)
          const Text('You have no reading lists yet. Create one in Lists.'),
        for (final list in lists)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(list.name),
            subtitle: Text('${list.issues.length} issues'),
            value: list.issues.contains(issue),
            onChanged: (_) =>
                LibraryActions.of(context).toggleInList(list, issue),
          ),
      ],
    );
  }
}
