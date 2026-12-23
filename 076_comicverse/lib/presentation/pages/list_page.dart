import 'package:comicverse/core/core.dart';

import '../../domain/library.dart';
import '../cubits/library_actions.dart';
import '../widgets/comic_cover.dart';
import '../widgets/library_view.dart';
import 'issue_page.dart';
import 'lists_page.dart';
import 'reader_page.dart';

/// Issues of one list in reading order; drag to reorder, swipe to remove.
class ListPage extends StatelessWidget {
  const ListPage({super.key, required this.id});

  final String id;

  Future<void> _delete(BuildContext context, ReadingList list) async {
    final lists = context.read<CollectionCubit<ReadingList>>();
    lists.remove(list.id);
    context
      ..undoable('${list.name} deleted', () => lists.add(list))
      ..pop<void>();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final list = library.lists.where((l) => l.id == id).firstOrNull;
    if (list == null) return Scaffold(appBar: AppBar());
    final cubit = context.read<CollectionCubit<ReadingList>>();
    final next = library.nextInList(list, DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(list.name),
        actions: [
          IconButton(
            tooltip: 'Add issues',
            onPressed: () => context.push<void>(AddIssuesPage(listId: id)),
            icon: const Icon(Icons.playlist_add_rounded),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'List options',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: () =>
                    context.sheet<void>((_) => ListFormSheet(list: list)),
                child: const Text('Edit details'),
              ),
              PopupMenuItem(
                value: () => _delete(context, list),
                child: const Text('Delete list'),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: next == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  onPressed: () => context.push<void>(ReaderPage(ref: next)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    'Read ${library.seriesOf(next.seriesId)!.title} '
                    '#${next.issue}',
                  ),
                ),
              ),
            ),
      body: list.issues.isEmpty
          ? EmptyState(
              icon: Icons.playlist_add_rounded,
              title: 'No issues in this list',
              message: 'Add issues from any series, then drag them into order.',
              actionLabel: 'Add issues',
              onAction: () => context.push<void>(AddIssuesPage(listId: id)),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 8, 24),
              header: Padding(
                padding: const EdgeInsets.only(bottom: 10, right: 8),
                child: Text(
                  [
                    if (list.description.isNotEmpty) list.description,
                    '${library.readInList(list)} of ${list.issues.length} read',
                  ].join('\n'),
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
              itemCount: list.issues.length,
              onReorderItem: (from, to) => cubit.update(list.move(from, to)),
              itemBuilder: (context, i) => _ListIssue(
                key: ValueKey(list.issues[i].key),
                library: library,
                list: list,
                position: i,
              ),
            ),
    );
  }
}

class _ListIssue extends StatelessWidget {
  const _ListIssue({
    super.key,
    required this.library,
    required this.list,
    required this.position,
  });

  final Library library;
  final ReadingList list;
  final int position;

  @override
  Widget build(BuildContext context) {
    final ref = list.issues[position];
    final series = library.seriesOf(ref.seriesId);
    if (series == null) return const SizedBox.shrink();
    final isRead = library.isRead(ref);
    return Dismissible(
      key: ValueKey('swipe-${ref.key}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: context.colors.error,
        child: Icon(
          Icons.playlist_remove_rounded,
          color: context.colors.onError,
        ),
      ),
      onDismissed: (_) {
        final lists = context.read<CollectionCubit<ReadingList>>()
          ..update(list.toggle(ref));
        context.undoable('Removed from list', () => lists.update(list));
      },
      child: IssueRow(
        series: series,
        issue: ref.issue,
        title: '${position + 1}. ${series.title} #${ref.issue}',
        subtitle: isRead ? 'Read' : series.writer,
        onTap: () => context.push<void>(IssuePage(ref: ref)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isRead)
              Icon(Icons.check_circle_rounded, color: context.colors.primary),
            ReorderableDragStartListener(
              index: position,
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.drag_handle_rounded),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Picks issues for a list: choose a series, then tap its numbers.
class AddIssuesPage extends StatelessWidget {
  const AddIssuesPage({super.key, required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context) {
    final library = context.watchLibrary();
    final list = library.lists.where((l) => l.id == listId).firstOrNull;
    if (list == null) return Scaffold(appBar: AppBar());
    final series = [...library.series]
      ..sort((a, b) => a.title.compareTo(b.title));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add issues'),
        actions: [
          TextButton(
            onPressed: () => context.pop<void>(),
            child: const Text('Done'),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: series.length,
        itemBuilder: (context, i) {
          final s = series[i];
          final picked = list.issues.where((r) => r.seriesId == s.id).length;
          return ExpansionTile(
            title: Text(s.title),
            subtitle: Text(
              picked == 0
                  ? '${s.issuesOut(DateTime.now())} issues'
                  : '$picked in this list',
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedAlignment: Alignment.centerLeft,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var n = 1; n <= s.issuesOut(DateTime.now()); n++)
                    _IssueChip(list: list, issue: IssueRef(s.id, n)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _IssueChip extends StatelessWidget {
  const _IssueChip({required this.list, required this.issue});

  final ReadingList list;
  final IssueRef issue;

  @override
  Widget build(BuildContext context) {
    final isPicked = list.issues.contains(issue);
    return FilterChip(
      label: Text(
        '#${issue.issue}',
        style: TextStyle(color: isPicked ? context.colors.onPrimary : null),
      ),
      selected: isPicked,
      onSelected: (_) => LibraryActions.of(context).toggleInList(list, issue),
    );
  }
}
