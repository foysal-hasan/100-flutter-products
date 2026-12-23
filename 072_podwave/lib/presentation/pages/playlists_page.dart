import 'package:podwave/core/core.dart';

import '../../domain/smart_playlist.dart';
import '../listener_context.dart';
import 'playlist_editor_page.dart';
import 'playlist_page.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final playlists = context.all<SmartPlaylist>();
    final library = context.library;
    void create() => context.push<void>(const PlaylistEditorPage());
    return Scaffold(
      appBar: AppBar(title: const Text('Smart playlists')),
      floatingActionButton: playlists.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: create,
              icon: const Icon(Icons.add_rounded),
              label: const Text('New playlist'),
            ),
      body: playlists.isEmpty
          ? EmptyState(
              icon: Icons.auto_awesome_motion_rounded,
              title: 'Playlists that fill themselves',
              message: 'Set the rules once. New episodes join on their own.',
              actionLabel: 'Create a playlist',
              onAction: create,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
              itemCount: playlists.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (context, i) {
                final playlist = playlists[i];
                final episodes = playlist.resolve(library);
                final total = episodes.fold(
                  Duration.zero,
                  (sum, e) => sum + e.duration,
                );
                return AppCard(
                  onTap: () =>
                      context.push<void>(PlaylistPage(playlistId: playlist.id)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(playlist.name, style: context.text.titleLarge),
                      const SizedBox(height: Gap.xs),
                      Text(
                        playlist.summary,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Gap.md),
                      Pill(
                        '${episodes.length} episodes, ${longDuration(total)}',
                        color: context.colors.onSurface,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
