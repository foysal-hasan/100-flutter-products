import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../../domain/smart_playlist.dart';
import '../listener_context.dart';
import '../widgets/cover_art.dart';
import '../widgets/mini_player.dart';
import '../widgets/podcast_widgets.dart';
import 'episode_page.dart';
import 'inbox_page.dart';
import 'playlist_page.dart';
import 'podwave_settings_page.dart';

/// Where listening starts: resume, new episodes and playlists.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final name = context
        .watch<AccountCubit>()
        .state
        .user
        ?.name
        .split(' ')
        .first;
    return Scaffold(
      appBar: AppBar(
        title: Text(name == null ? 'Listen' : 'Hi, $name'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push<void>(const PodwaveSettingsPage()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: CollectionView<Episode>(
        builder: (context, _) {
          final library = context.library;
          final inProgress = library.inProgress;
          final inbox = library.inbox;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (inProgress.isNotEmpty) ...[
                const SectionHeader(
                  'Pick up where you left off',
                  padding: EdgeInsets.only(bottom: Gap.md),
                ),
                _ResumeCard(inProgress.first),
                for (final episode in inProgress.skip(1).take(2))
                  EpisodeTile(episode),
              ],
              SectionHeader(
                'New for you',
                actionLabel: inbox.isEmpty ? null : 'All ${inbox.length}',
                onAction: () => context.push<void>(const InboxPage()),
              ),
              if (inbox.isEmpty)
                const _CaughtUp()
              else
                for (final episode in inbox.take(4)) EpisodeTile(episode),
              const SectionHeader('Your playlists'),
              const _PlaylistStrip(),
            ],
          );
        },
      ),
    );
  }
}

class _ResumeCard extends StatelessWidget {
  const _ResumeCard(this.episode);

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final show = context.showOf(episode);
    final state = context.library.stateOf(episode.id);
    final chapter = episode.chapterAt(state.position);
    return AppCard(
      onTap: () => context.push<void>(EpisodePage(episodeId: episode.id)),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox.square(dimension: 116, child: ShowArt(show)),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleLarge?.copyWith(height: 1.2),
                    ),
                    const SizedBox(height: Gap.xs),
                    if (chapter >= 0)
                      Text(
                        episode.chapters[chapter].title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(
                      value:
                          state.position.inSeconds / episode.duration.inSeconds,
                      minHeight: 5,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${longDuration(episode.duration - state.position)} to go',
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Gap.lg),
              PlayButton(episode),
            ],
          ),
        ],
      ),
    );
  }
}

class _CaughtUp extends StatelessWidget {
  const _CaughtUp();

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: () => AppShell.goTo(context, 1),
    child: const Row(
      spacing: Gap.md,
      children: [
        Icon(Icons.done_all_rounded),
        Expanded(child: Text('All caught up. Find another show to follow.')),
        Icon(Icons.chevron_right_rounded),
      ],
    ),
  );
}

class _PlaylistStrip extends StatelessWidget {
  const _PlaylistStrip();

  @override
  Widget build(BuildContext context) {
    final playlists = context.all<SmartPlaylist>();
    final library = context.library;
    return Column(
      spacing: Gap.sm,
      children: [
        for (final playlist in playlists)
          AppCard(
            padding: const EdgeInsets.all(Gap.md),
            onTap: () =>
                context.push<void>(PlaylistPage(playlistId: playlist.id)),
            child: Row(
              children: [
                Icon(
                  Icons.auto_awesome_motion_rounded,
                  color: context.colors.primary,
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(playlist.name, style: context.text.titleSmall),
                      Text(
                        playlist.summary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${playlist.resolve(library).length}',
                  style: context.text.titleMedium,
                ),
              ],
            ),
          ),
        if (playlists.isEmpty)
          const Text('Create a smart playlist from your library.'),
      ],
    );
  }
}
