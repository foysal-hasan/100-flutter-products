import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/download_cubit.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';
import '../pages/episode_page.dart';
import '../pages/show_page.dart';
import 'cover_art.dart';
import 'episode_actions.dart';

class SubscribeButton extends StatelessWidget {
  const SubscribeButton(this.show, {super.key});

  final Show show;

  @override
  Widget build(BuildContext context) {
    void toggle() => context.store<Show>().update(
      show.copyWith(isSubscribed: !show.isSubscribed),
    );
    return show.isSubscribed
        ? OutlinedButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.check_rounded),
            label: const Text('Following'),
          )
        : FilledButton.icon(
            onPressed: toggle,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Follow'),
          );
  }
}

/// Cover with title and host underneath.
class ShowPoster extends StatelessWidget {
  const ShowPoster(this.show, {super.key});

  final Show show;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(22),
    onTap: () => context.push<void>(ShowPage(showId: show.id)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 1, child: ShowArt(show, radius: 22)),
        const SizedBox(height: Gap.sm),
        Text(
          show.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        Text(
          show.host,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

/// Episode in a list: opens its page, plays, and offers more actions.
class EpisodeTile extends StatelessWidget {
  const EpisodeTile(
    this.episode, {
    super.key,
    this.showCover = true,
    this.trailing,
  });

  final Episode episode;
  final bool showCover;

  /// Replaces the actions button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final state = context.library.stateOf(episode.id);
    final downloading = context.select<DownloadCubit, double?>(
      (c) => c.state[episode],
    );
    final muted = context.colors.onSurfaceVariant;
    final status = state.isPlayed
        ? 'Played'
        : state.isInProgress
        ? '${longDuration(episode.duration - state.position)} to go'
        : longDuration(episode.duration);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push<void>(EpisodePage(episodeId: episode.id)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.sm),
        child: Row(
          children: [
            if (showCover) ...[
              SizedBox.square(
                dimension: 56,
                child: ShowArt(context.showOf(episode), radius: 14),
              ),
              const SizedBox(width: Gap.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    episode.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      height: 1.25,
                      color: state.isPlayed ? muted : null,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (state.isStarred)
                        const Padding(
                          padding: EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: Color(0xFFF59E0B),
                          ),
                        ),
                      if (state.isDownloaded)
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: Icon(
                            Icons.download_done_rounded,
                            size: 14,
                            color: context.colors.primary,
                          ),
                        ),
                      Flexible(
                        child: Text(
                          downloading != null
                              ? 'Downloading ${Fmt.percent(downloading)}'
                              : '${Fmt.dayMonth(episode.publishedAt)} · $status',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(color: muted),
                        ),
                      ),
                    ],
                  ),
                  if (state.isInProgress || downloading != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(
                        minHeight: 3,
                        borderRadius: BorderRadius.circular(3),
                        value:
                            downloading ??
                            state.position.inSeconds /
                                episode.duration.inSeconds,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Gap.xs),
            trailing ??
                IconButton(
                  tooltip: 'Episode actions',
                  onPressed: () => context.sheet<void>(
                    (_) => EpisodeActionsSheet(episode: episode),
                  ),
                  icon: const Icon(Icons.more_vert_rounded),
                ),
            PlayButton(episode),
          ],
        ),
      ),
    );
  }
}

class PlayButton extends StatelessWidget {
  const PlayButton(this.episode, {super.key});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<PlayerCubit, bool>(
      (c) => c.state.isPlaying && c.state.current?.id == episode.id,
    );
    return IconButton.filledTonal(
      tooltip: isPlaying ? 'Pause episode' : 'Play episode',
      onPressed: () => context.player.play(episode),
      icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
    );
  }
}
