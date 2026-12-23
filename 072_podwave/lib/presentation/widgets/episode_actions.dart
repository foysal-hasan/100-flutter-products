import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/download_cubit.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../pages/show_page.dart';

/// Everything that can be done with an episode, in one sheet.
class EpisodeActionsSheet extends StatelessWidget {
  const EpisodeActionsSheet({super.key, required this.episode});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final state = context.library.stateOf(episode.id);
    final isQueued = context.select<PlayerCubit, bool>(
      (c) => c.state.queue.contains(episode),
    );
    final isDownloading = context.select<DownloadCubit, bool>(
      (c) => c.state.containsKey(episode),
    );
    final show = context.showOf(episode);
    void close(VoidCallback action) {
      context.pop<void>();
      action();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(episode.title, style: context.text.titleLarge),
        Text(
          '${show?.title ?? ''} · ${longDuration(episode.duration)}',
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.sm),
        _Action(
          icon: Icons.playlist_play_rounded,
          label: 'Play next',
          onTap: () => close(() {
            context.player.playNext(episode);
            context.toast('Plays next');
          }),
        ),
        _Action(
          icon: isQueued
              ? Icons.playlist_remove_rounded
              : Icons.playlist_add_rounded,
          label: isQueued ? 'Remove from queue' : 'Add to queue',
          onTap: () => close(
            () => context.toast(
              context.player.toggleQueued(episode)
                  ? 'Added to queue'
                  : 'Removed from queue',
            ),
          ),
        ),
        _Action(
          icon: state.isStarred
              ? Icons.star_rounded
              : Icons.star_outline_rounded,
          label: state.isStarred ? 'Remove star' : 'Star',
          onTap: () => close(
            () => context.changeEpisode(
              episode.id,
              (s) => s.copyWith(isStarred: !s.isStarred),
            ),
          ),
        ),
        _Action(
          icon: state.isPlayed
              ? Icons.radio_button_unchecked_rounded
              : Icons.check_circle_outline_rounded,
          label: state.isPlayed ? 'Mark as unplayed' : 'Mark as played',
          onTap: () => close(
            () => context.changeEpisode(
              episode.id,
              (s) => s.copyWith(isPlayed: !s.isPlayed, position: Duration.zero),
            ),
          ),
        ),
        if (isDownloading)
          _Action(
            icon: Icons.cancel_outlined,
            label: 'Cancel download',
            onTap: () =>
                close(() => context.read<DownloadCubit>().cancel(episode)),
          )
        else
          _Action(
            icon: state.isDownloaded
                ? Icons.delete_outline_rounded
                : Icons.download_rounded,
            label: state.isDownloaded
                ? 'Remove download'
                : 'Download (${episode.megabytes.round()} MB)',
            onTap: () => close(
              () => state.isDownloaded
                  ? context.changeEpisode(
                      episode.id,
                      (s) => s.copyWith(isDownloaded: false),
                    )
                  : context.download(episode),
            ),
          ),
        _Action(
          icon: Icons.podcasts_rounded,
          label: 'Go to show',
          onTap: () =>
              close(() => context.push<void>(ShowPage(showId: episode.showId))),
        ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Icon(icon),
    title: Text(label),
    onTap: onTap,
  );
}
