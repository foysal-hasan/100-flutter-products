import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import 'album_page.dart';
import 'artist_page.dart';

/// New albums of followed artists, and who is followed.
class ReleasesPage extends StatelessWidget {
  const ReleasesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final artists = context.all<Artist>();
    final releases = newReleases(
      context.all<Album>(),
      artists,
      now: DateTime.now(),
    );
    final tracks = context.all<Track>();
    final followed = artists.where((a) => a.isFollowed).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('New releases')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Text(
            'From the last 60 days, by artists you follow.',
            style: context.text.bodyLarge?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Gap.lg),
          if (releases.isEmpty)
            const EmptyState(
              icon: Icons.album_outlined,
              title: 'Quiet for now',
              message: 'Follow more artists to hear about their next record.',
            ),
          for (final album in releases)
            Padding(
              padding: const EdgeInsets.only(bottom: Gap.md),
              child: AppCard(
                padding: const EdgeInsets.all(Gap.md),
                onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 84,
                      child: Sleeve(
                        motif: album.motif,
                        colorValue: album.colorValue,
                      ),
                    ),
                    const SizedBox(width: Gap.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(album.title, style: context.text.titleMedium),
                          Text(album.artist),
                          Text(
                            '${Fmt.date(album.releasedAt)} · '
                            '${album.tracksIn(tracks).length} songs',
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Play ${album.title}',
                      onPressed: () => context.player.playAll(
                        album.tracksIn(tracks),
                        source: album.title,
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                    ),
                  ],
                ),
              ),
            ),
          SectionHeader('Following (${followed.length})'),
          for (final artist in followed) ArtistTile(artist),
        ],
      ),
    );
  }
}
