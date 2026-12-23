import 'package:threadly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/timeline.dart';
import '../cubits/notes_cubit.dart';
import '../safety/undo_toast.dart';
import '../widgets/lookups.dart';
import '../widgets/note_tile.dart';
import 'compose_page.dart';

/// Bookmarks and drafts.
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NotesCubit>().items;
    final drafts = [...context.watch<CollectionCubit<Draft>>().items]
      ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    final rules = context.watchRules();
    final counts = replyCounts(notes);
    final all = notes.where((n) => n.isBookmarked && rules.canSee(n));
    final shown =
        all
            .where(
              (n) => '${n.body} ${context.nameOf(n.authorId)}'
                  .toLowerCase()
                  .contains(_query.toLowerCase()),
            )
            .toList()
          ..sort((a, b) => b.postedAt.compareTo(a.postedAt));
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: context.colors.outlineVariant,
            tabs: [
              Tab(text: 'Bookmarks ${all.length}'),
              Tab(text: 'Drafts ${drafts.length}'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            all.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'No bookmarks',
                    message: 'Save notes to read again. Only you see them.',
                  )
                : ListView(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SearchField(
                          hint: 'Search bookmarks',
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                      if (shown.isEmpty)
                        const EmptyState(
                          icon: Icons.search_off_rounded,
                          title: 'No bookmark matches',
                        ),
                      for (final note in shown)
                        NoteTile(note: note, replyCount: counts[note.id] ?? 0),
                    ],
                  ),
            drafts.isEmpty
                ? const EmptyState(
                    icon: Icons.edit_note_rounded,
                    title: 'No drafts',
                    message: 'Close a note before posting to keep it here.',
                  )
                : ListView(
                    children: [for (final draft in drafts) _DraftTile(draft)],
                  ),
          ],
        ),
      ),
    );
  }
}

class _DraftTile extends StatelessWidget {
  const _DraftTile(this.draft);

  final Draft draft;

  void _delete(BuildContext context) {
    final cubit = context.read<CollectionCubit<Draft>>();
    cubit.remove(draft.id);
    showUndo(
      ScaffoldMessenger.of(context),
      'Draft deleted',
      () => cubit.add(draft),
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => context.push<void>(ComposePage(draft: draft)),
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: context.colors.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  draft.parts.first,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyLarge,
                ),
                Text(
                  [
                    if (draft.parts.length > 1) '${draft.parts.length} parts',
                    if (draft.replyToId != null) 'reply',
                    'saved ${Fmt.ago(draft.savedAt)}',
                  ].join('  ·  '),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Delete draft',
            onPressed: () => _delete(context),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
    ),
  );
}
