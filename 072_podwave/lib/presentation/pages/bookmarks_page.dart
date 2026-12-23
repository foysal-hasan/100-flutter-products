import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../listener_context.dart';
import '../widgets/bookmark_widgets.dart';
import '../widgets/mini_player.dart';

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final episodes = {for (final e in context.all<Episode>()) e.id: e};
    final all = [...context.all<Bookmark>()]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final b in all)
        if (episodes[b.episodeId] case final episode?)
          if (b.note.toLowerCase().contains(q) ||
              episode.title.toLowerCase().contains(q))
            (b, episode),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      bottomNavigationBar: const MiniPlayer(),
      body: all.isEmpty
          ? const EmptyState(
              icon: Icons.bookmark_add_outlined,
              title: 'No bookmarks yet',
              message: 'Tap Bookmark in the player to keep a moment.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                SearchField(
                  hint: 'Search notes and episodes',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: Gap.lg),
                if (shown.isEmpty)
                  const EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No bookmark says that',
                  ),
                for (final (bookmark, episode) in shown)
                  BookmarkTile(
                    bookmark: bookmark,
                    episode: episode,
                    showEpisode: true,
                  ),
              ],
            ),
    );
  }
}
