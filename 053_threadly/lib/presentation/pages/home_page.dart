import 'package:threadly/core/core.dart';

import '../../domain/library.dart';
import '../../domain/timeline.dart';
import '../cubits/notes_cubit.dart';
import '../cubits/reading_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_tile.dart';
import '../widgets/notes_view.dart';
import 'circles_page.dart';
import 'compose_page.dart';

/// Ranked feed, chronological feed and the pinned circles, as tabs.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final pinned = context
        .watch<CollectionCubit<Circle>>()
        .items
        .where((c) => c.isPinned)
        .toList();
    return DefaultTabController(
      key: ValueKey(pinned.length),
      length: 2 + pinned.length,
      initialIndex: context.read<ReadingCubit>().state.opensOn.index,
      child: Scaffold(
        appBar: AppBar(
          title: const Text.rich(
            TextSpan(
              text: 'threadly',
              children: [
                TextSpan(
                  text: '.',
                  style: TextStyle(color: Color(0xFFE11D48)),
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Circles',
              onPressed: () => context.push<void>(const CirclesPage()),
              icon: const Icon(Icons.tune_rounded),
            ),
            const SizedBox(width: 8),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            dividerColor: context.colors.outlineVariant,
            tabs: [
              for (final feed in HomeFeed.values) Tab(text: feed.label),
              for (final circle in pinned) Tab(text: circle.name),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          heroTag: 'compose',
          tooltip: 'Compose',
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
          onPressed: () => context.push<void>(const ComposePage()),
          child: const Icon(Icons.edit_outlined),
        ),
        body: NotesView(
          builder: (context, notes) {
            final rules = context.watchRules();
            return TabBarView(
              children: [
                FeedList(
                  rules.ranked(notes, DateTime.now()),
                  emptyTitle: 'Nothing to recommend yet',
                ),
                FeedList(
                  rules.following(notes),
                  emptyTitle: 'Follow someone to start',
                ),
                for (final circle in pinned)
                  FeedList(
                    rules.chronological(notes, circle.memberIds.toSet()),
                    emptyTitle: '${circle.name} is quiet',
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class FeedList extends StatelessWidget {
  const FeedList(this.entries, {super.key, required this.emptyTitle});

  final List<FeedEntry> entries;
  final String emptyTitle;

  @override
  Widget build(BuildContext context) {
    final counts = replyCounts(context.watch<NotesCubit>().items);
    if (entries.isEmpty) {
      return EmptyState(icon: Icons.notes_rounded, title: emptyTitle);
    }
    return RefreshIndicator(
      onRefresh: context.read<NotesCubit>().load,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 88),
        itemCount: entries.length,
        itemBuilder: (_, i) => NoteTile(
          key: ValueKey(entries[i].note.id),
          note: entries[i].note,
          repostedBy: entries[i].repostedBy,
          replyCount: counts[entries[i].note.id] ?? 0,
        ),
      ),
    );
  }
}
