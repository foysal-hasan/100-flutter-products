import 'package:podwave/core/core.dart';

import '../../domain/smart_playlist.dart';
import '../listener_context.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'playlist_editor_page.dart';

class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    final playlist = context.watch<CollectionCubit<SmartPlaylist>>().byId(
      playlistId,
    );
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.auto_awesome_motion_rounded,
          title: 'This playlist was deleted',
        ),
      );
    }
    final episodes = playlist.resolve(context.library);
    final total = episodes.fold(Duration.zero, (sum, e) => sum + e.duration);
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Edit rules',
            onPressed: () =>
                context.push<void>(PlaylistEditorPage(existing: playlist)),
            icon: const Icon(Icons.tune_rounded),
          ),
          IconButton(
            tooltip: 'Delete playlist',
            onPressed: () => context
              ..pop<void>()
              ..removeWithUndo(playlist, '"${playlist.name}" deleted'),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(playlist.name, style: context.text.headlineMedium),
          const SizedBox(height: Gap.xs),
          Text(
            playlist.summary,
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (episodes.isEmpty)
            EmptyState(
              icon: Icons.filter_alt_off_rounded,
              title: 'Nothing matches right now',
              message: 'Loosen a rule, or wait for new episodes.',
              actionLabel: 'Edit rules',
              onAction: () =>
                  context.push<void>(PlaylistEditorPage(existing: playlist)),
            )
          else ...[
            FilledButton.icon(
              onPressed: () => context.player.playAll(episodes),
              icon: const Icon(Icons.play_arrow_rounded),
              label: Text('Play ${episodes.length}, ${longDuration(total)}'),
            ),
            const SizedBox(height: Gap.md),
            for (final episode in episodes) EpisodeTile(episode),
          ],
        ],
      ),
    );
  }
}
