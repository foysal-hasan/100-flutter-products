import 'package:podwave/core/core.dart';

import '../../domain/library.dart';
import '../../domain/podcast.dart';
import '../cubits/download_cubit.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../widgets/bookmark_widgets.dart';
import '../widgets/chapter_list.dart';
import '../widgets/cover_art.dart';
import '../widgets/episode_actions.dart';
import '../widgets/mini_player.dart';
import 'show_page.dart';

class EpisodePage extends StatelessWidget {
  const EpisodePage({super.key, required this.episodeId});

  final String episodeId;

  @override
  Widget build(BuildContext context) {
    final episode = context.watch<CollectionCubit<Episode>>().byId(episodeId);
    if (episode == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.headset_off_rounded,
          title: 'Episode unavailable',
        ),
      );
    }
    final show = context.showOf(episode);
    final bookmarks =
        context.all<Bookmark>().where((b) => b.episodeId == episode.id).toList()
          ..sort((a, b) => a.position.compareTo(b.position));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Episode actions',
            onPressed: () => context.sheet<void>(
              (_) => EpisodeActionsSheet(episode: episode),
            ),
            icon: const Icon(Icons.more_vert_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => context.push<void>(ShowPage(showId: episode.showId)),
            child: Row(
              children: [
                SizedBox.square(dimension: 64, child: ShowArt(show)),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(show?.title ?? '', style: context.text.titleMedium),
                      Text(
                        'Episode ${episode.number} · '
                        '${Fmt.date(episode.publishedAt)}',
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: Gap.lg),
          Text(episode.title, style: context.text.headlineMedium),
          const SizedBox(height: Gap.lg),
          _Actions(episode),
          const SizedBox(height: Gap.xl),
          Text(
            episode.notes,
            style: context.text.bodyLarge?.copyWith(height: 1.55),
          ),
          if (episode.chapters.isNotEmpty) ...[
            const SectionHeader('Chapters'),
            ChapterList(episode),
          ],
          if (bookmarks.isNotEmpty) ...[
            const SectionHeader('Your bookmarks'),
            for (final bookmark in bookmarks)
              BookmarkTile(bookmark: bookmark, episode: episode),
          ],
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.episode);

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final state = context.library.stateOf(episode.id);
    final (isPlaying, isQueued) = context.select<PlayerCubit, (bool, bool)>(
      (c) => (
        c.state.isPlaying && c.state.current == episode,
        c.state.queue.contains(episode),
      ),
    );
    final downloading = context.select<DownloadCubit, double?>(
      (c) => c.state[episode],
    );
    final left = longDuration(episode.duration - state.position);
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => context.player.play(episode),
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
            ),
            label: Text(
              isPlaying
                  ? 'Pause'
                  : state.isInProgress
                  ? 'Resume, $left to go'
                  : state.isPlayed
                  ? 'Play again'
                  : 'Play, $left',
            ),
          ),
        ),
        const SizedBox(height: Gap.sm),
        Row(
          spacing: Gap.sm,
          children: [
            Expanded(
              child: _SmallAction(
                icon: isQueued
                    ? Icons.playlist_add_check_rounded
                    : Icons.playlist_add_rounded,
                label: isQueued ? 'Queued' : 'Queue',
                isActive: isQueued,
                onTap: () => context.player.toggleQueued(episode),
              ),
            ),
            Expanded(
              child: _SmallAction(
                icon: state.isDownloaded
                    ? Icons.download_done_rounded
                    : Icons.download_rounded,
                label: downloading != null
                    ? Fmt.percent(downloading)
                    : state.isDownloaded
                    ? 'Saved'
                    : '${episode.megabytes.round()} MB',
                isActive: state.isDownloaded,
                onTap: () => downloading != null
                    ? context.read<DownloadCubit>().cancel(episode)
                    : state.isDownloaded
                    ? context.changeEpisode(
                        episode.id,
                        (s) => s.copyWith(isDownloaded: false),
                      )
                    : context.download(episode),
              ),
            ),
            Expanded(
              child: _SmallAction(
                icon: state.isStarred
                    ? Icons.star_rounded
                    : Icons.star_outline_rounded,
                label: state.isStarred ? 'Starred' : 'Star',
                isActive: state.isStarred,
                onTap: () => context.changeEpisode(
                  episode.id,
                  (s) => s.copyWith(isStarred: !s.isStarred),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SmallAction extends StatelessWidget {
  const _SmallAction({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(vertical: 10),
    onTap: onTap,
    child: Column(
      children: [
        Icon(icon, color: isActive ? context.colors.primary : null),
        const SizedBox(height: 4),
        Text(label, style: context.text.labelMedium),
      ],
    ),
  );
}
