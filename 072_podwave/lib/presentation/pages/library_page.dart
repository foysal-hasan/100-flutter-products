import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/listening.dart';
import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'bookmarks_page.dart';
import 'downloads_page.dart';
import 'history_page.dart';
import 'playlists_page.dart';
import 'stats_page.dart';

/// Followed shows and everything the listener collected.
class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.library;
    final shows = library.shows.where((s) => s.isSubscribed).toList()
      ..sort((a, b) => a.title.compareTo(b.title));
    final week = ListeningStats(context.all<ListenSession>()).listenedWithin(7);
    return Scaffold(
      appBar: AppBar(title: const Text('Library')),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Card(
            child: Column(
              children: [
                const _Entry(
                  icon: Icons.auto_awesome_motion_rounded,
                  title: 'Smart playlists',
                  page: PlaylistsPage(),
                ),
                _Entry(
                  icon: Icons.download_rounded,
                  title: 'Downloads',
                  value: '${library.downloadedMegabytes.round()} MB',
                  page: const DownloadsPage(),
                ),
                _Entry(
                  icon: Icons.bookmark_outline_rounded,
                  title: 'Bookmarks',
                  value: '${context.all<Bookmark>().length}',
                  page: const BookmarksPage(),
                ),
                _Entry(
                  icon: Icons.history_rounded,
                  title: 'History and stars',
                  value: '${library.history.length}',
                  page: const HistoryPage(),
                ),
                _Entry(
                  icon: Icons.bar_chart_rounded,
                  title: 'Stats',
                  value: '${longDuration(week)} this week',
                  page: const StatsPage(),
                ),
              ],
            ),
          ),
          SectionHeader('Following (${shows.length})'),
          if (shows.isEmpty)
            EmptyState(
              icon: Icons.podcasts_rounded,
              title: 'No shows yet',
              message: 'Follow a show to see it here.',
              actionLabel: 'Discover shows',
              onAction: () => AppShell.goTo(context, 1),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 210,
                mainAxisSpacing: Gap.lg,
                crossAxisSpacing: Gap.lg,
                childAspectRatio: .76,
              ),
              itemCount: shows.length,
              itemBuilder: (_, i) => ShowPoster(shows[i]),
            ),
        ],
      ),
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({
    required this.icon,
    required this.title,
    required this.page,
    this.value,
  });

  final IconData icon;
  final String title;
  final String? value;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: context.colors.primary),
    title: Text(title),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Text(
            value!,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
        const Icon(Icons.chevron_right_rounded),
      ],
    ),
    onTap: () => context.push<void>(page),
  );
}
