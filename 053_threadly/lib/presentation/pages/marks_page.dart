import 'package:threadly/core/core.dart';

import '../../domain/note.dart';
import '../cubits/notes_cubit.dart';
import '../safety/safety_cubit.dart';
import '../widgets/lookups.dart';
import '../widgets/note_tile.dart';
import '../widgets/writer_tile.dart';

/// Who liked, reposted and quoted one of the user's notes.
class MarksPage extends StatelessWidget {
  const MarksPage({super.key, required this.noteId});

  final String noteId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<NotesCubit>();
    final safety = context.watch<SafetyCubit>();
    final writers = context.watch<WritersCubit>();
    final note = cubit.byId(noteId);
    final quotes = cubit.items
        .where((n) => n.quoteId == noteId && !safety.isBlocked(n.authorId))
        .toList();
    Widget people(List<Mark> marks, String empty) {
      final shown = [
        for (final mark in marks)
          if (!safety.isBlocked(mark.by)) ?writers.byId(mark.by),
      ];
      return shown.isEmpty
          ? EmptyState(icon: Icons.people_outline_rounded, title: empty)
          : ListView(children: [for (final w in shown) WriterTile(w)]);
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reactions'),
          bottom: TabBar(
            dividerColor: context.colors.outlineVariant,
            tabs: [
              Tab(text: 'Likes ${Fmt.compact(note?.likeCount ?? 0)}'),
              Tab(text: 'Reposts ${Fmt.compact(note?.repostCount ?? 0)}'),
              Tab(text: 'Quotes ${quotes.length}'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            people(note?.recentLikes ?? const [], 'No likes yet'),
            people(note?.recentReposts ?? const [], 'No reposts yet'),
            quotes.isEmpty
                ? const EmptyState(
                    icon: Icons.format_quote_rounded,
                    title: 'Nobody quoted this yet',
                  )
                : ListView(
                    children: [
                      for (final quote in quotes)
                        NoteTile(note: quote, replyCount: 0),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}
