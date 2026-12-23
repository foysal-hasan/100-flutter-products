import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../cubits/player_cubit.dart';
import '../music_context.dart';
import 'covers.dart';
import 'track_menu.dart';

class LikeButton extends StatelessWidget {
  const LikeButton(this.trackId, {super.key});

  final String trackId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Track>>();
    final track = cubit.byId(trackId);
    final liked = track?.isLiked ?? false;
    return IconButton(
      tooltip: liked ? 'Unlike' : 'Like',
      onPressed: track == null
          ? null
          : () => cubit.update(track.copyWith(isLiked: !liked)),
      icon: Icon(
        liked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
        color: liked ? context.colors.primary : null,
      ),
    );
  }
}

/// A row that plays [tracks] starting from [index].
class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.tracks,
    required this.index,
    this.source = '',
    this.isNumbered = false,
    this.subtitle,
    this.trailing,
  });

  final List<Track> tracks;
  final int index;

  /// Name of the list, shown by the player.
  final String source;

  /// Shows the position instead of the sleeve, for albums.
  final bool isNumbered;
  final String? subtitle;

  /// Replaces the like button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final track = tracks[index];
    final (isCurrent, isPlaying) = context.select<PlayerCubit, (bool, bool)>(
      (c) => (c.state.current?.id == track.id, c.state.isPlaying),
    );
    final marker = Icon(
      isPlaying ? Icons.graphic_eq_rounded : Icons.pause_rounded,
      color: context.colors.primary,
      size: 22,
    );
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => context.player.playAll(tracks, index: index, source: source),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            if (isNumbered)
              SizedBox(
                width: 36,
                child: isCurrent
                    ? Align(alignment: Alignment.centerLeft, child: marker)
                    : Text(
                        '${index + 1}',
                        style: context.text.titleMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
              )
            else ...[
              SizedBox.square(dimension: 48, child: Cover(track)),
              const SizedBox(width: Gap.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontSize: 15,
                      color: isCurrent ? context.colors.primary : null,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle ??
                        '${track.artist} · ${Fmt.clock(track.duration)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isCurrent && !isNumbered) marker,
            trailing ?? LikeButton(track.id),
            IconButton(
              tooltip: 'More for ${track.title}',
              visualDensity: VisualDensity.compact,
              onPressed: () => context.sheet<void>((_) => TrackMenu(track)),
              icon: const Icon(Icons.more_vert_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class PlayButtons extends StatelessWidget {
  const PlayButtons(this.tracks, {super.key, required this.source});

  final List<Track> tracks;
  final String source;

  @override
  Widget build(BuildContext context) => Row(
    spacing: Gap.md,
    children: [
      Expanded(
        child: FilledButton.icon(
          onPressed: tracks.isEmpty
              ? null
              : () => context.player.playAll(tracks, source: source),
          icon: const Icon(Icons.play_arrow_rounded),
          label: const Text('Play'),
        ),
      ),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: tracks.isEmpty
              ? null
              : () => context.player.playAll(
                  tracks,
                  shuffle: true,
                  source: source,
                ),
          icon: const Icon(Icons.shuffle_rounded),
          label: const Text('Shuffle'),
        ),
      ),
    ],
  );
}

/// Sleeve with title and one line underneath.
class SleeveCard extends StatelessWidget {
  const SleeveCard({
    super.key,
    required this.art,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final Widget art;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: onTap,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(aspectRatio: 1, child: art),
        const SizedBox(height: Gap.sm),
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.text.titleSmall,
        ),
        Text(
          subtitle,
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
