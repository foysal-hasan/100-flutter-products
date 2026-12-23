import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/recommendations.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/mini_player.dart';
import '../widgets/track_widgets.dart';
import 'album_page.dart';

class ArtistPage extends StatelessWidget {
  const ArtistPage({super.key, required this.artistId});

  final String artistId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Artist>>();
    final artist = cubit.byId(artistId);
    if (artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.person_off_outlined,
          title: 'Artist unavailable',
        ),
      );
    }
    final library = context.all<Track>();
    final plays = {
      for (final r in context.replay().topTracks) r.item.id: r.plays,
    };
    final songs = library.where((t) => t.artistId == artistId).toList()
      ..sort((a, b) => (plays[b.id] ?? 0).compareTo(plays[a.id] ?? 0));
    final albums = context
        .all<Album>()
        .where((a) => a.artistId == artistId)
        .toList();
    final similar = {
      for (final t in similarTo(
        songs.take(3).toList(),
        [
          for (final t in library)
            if (t.artistId != artistId) t,
        ],
        count: 12,
        perArtist: 1,
      ))
        t.artistId,
    };
    final top = songs.take(5).toList();
    final played = songs.fold<int>(0, (sum, t) => sum + (plays[t.id] ?? 0));
    return Scaffold(
      appBar: AppBar(),
      bottomNavigationBar: const MiniPlayer(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          Row(
            children: [
              ArtistPortrait(artist, size: 112),
              const SizedBox(width: Gap.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(artist.name, style: context.text.headlineSmall),
                    Text('${artist.genre} · ${artist.home}'),
                    Text(
                      '${Fmt.compact(artist.listeners)} monthly listeners',
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Gap.sm),
                    _FollowButton(artist),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Gap.lg),
          Text(artist.bio, style: context.text.bodyLarge),
          const SizedBox(height: Gap.lg),
          PlayButtons(songs, source: artist.name),
          SectionHeader(
            'Popular with you',
            actionLabel: played == 0 ? null : '$played plays',
          ),
          for (var i = 0; i < top.length; i++)
            TrackTile(tracks: top, index: i, source: artist.name),
          const SectionHeader('Albums'),
          SizedBox(
            height: 196,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: albums.length,
              separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
              itemBuilder: (context, i) => SizedBox(
                width: 148,
                child: SleeveCard(
                  art: Sleeve(
                    motif: albums[i].motif,
                    colorValue: albums[i].colorValue,
                  ),
                  title: albums[i].title,
                  subtitle: '${albums[i].releasedAt.year}',
                  onTap: () =>
                      context.push<void>(AlbumPage(albumId: albums[i].id)),
                ),
              ),
            ),
          ),
          const SectionHeader('Similar artists'),
          for (final id in similar.take(3))
            if (cubit.byId(id) case final other?) ArtistTile(other),
        ],
      ),
    );
  }
}

class _FollowButton extends StatelessWidget {
  const _FollowButton(this.artist);

  final Artist artist;

  @override
  Widget build(BuildContext context) {
    void toggle() => context.store<Artist>().update(
      artist.copyWith(isFollowed: !artist.isFollowed),
    );
    const size = Size(64, 38);
    return artist.isFollowed
        ? OutlinedButton(
            style: OutlinedButton.styleFrom(minimumSize: size),
            onPressed: toggle,
            child: const Text('Following'),
          )
        : FilledButton(
            style: FilledButton.styleFrom(minimumSize: size),
            onPressed: toggle,
            child: const Text('Follow'),
          );
  }
}

class ArtistTile extends StatelessWidget {
  const ArtistTile(this.artist, {super.key, this.trailing});

  final Artist artist;
  final String? trailing;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => context.push<void>(ArtistPage(artistId: artist.id)),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Row(
        children: [
          ArtistPortrait(artist, size: 52),
          const SizedBox(width: Gap.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(artist.name, style: context.text.titleSmall),
                Text(
                  artist.genre,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null)
            Text(trailing!, style: context.text.labelLarge)
          else if (artist.isFollowed)
            Icon(Icons.check_rounded, color: context.colors.primary),
          const SizedBox(width: Gap.xs),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}
