import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/track_widgets.dart';
import '../widgets/tracklist_scaffold.dart';
import 'artist_page.dart';

class AlbumPage extends StatelessWidget {
  const AlbumPage({super.key, required this.albumId});

  final String albumId;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Album>>();
    final album = cubit.byId(albumId);
    if (album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.album_outlined,
          title: 'Album unavailable',
        ),
      );
    }
    final more = cubit.items
        .where((a) => a.artistId == album.artistId && a.id != album.id)
        .toList();
    return TracklistScaffold(
      title: album.title,
      subtitle: album.artist,
      onSubtitleTap: () =>
          context.push<void>(ArtistPage(artistId: album.artistId)),
      tracks: album.tracksIn(context.all<Track>()),
      tint: Color(album.colorValue),
      art: Sleeve(motif: album.motif, colorValue: album.colorValue, radius: 8),
      isNumbered: true,
      actions: [
        IconButton(
          tooltip: album.isSaved ? 'Remove from library' : 'Save to library',
          onPressed: () =>
              cubit.update(album.copyWith(isSaved: !album.isSaved)),
          icon: Icon(
            album.isSaved
                ? Icons.check_circle_rounded
                : Icons.add_circle_outline_rounded,
            color: album.isSaved ? context.colors.primary : null,
          ),
        ),
      ],
      children: [
        const SizedBox(height: Gap.lg),
        Text(album.note, style: context.text.bodyLarge),
        const SizedBox(height: 4),
        Text(
          '${album.genre} · released ${Fmt.date(album.releasedAt)}',
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        if (more.isNotEmpty) ...[
          SectionHeader('More by ${album.artist}'),
          for (final other in more)
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 150,
                child: SleeveCard(
                  art: Sleeve(motif: other.motif, colorValue: other.colorValue),
                  title: other.title,
                  subtitle: '${other.releasedAt.year}',
                  onTap: () => context.push<void>(AlbumPage(albumId: other.id)),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
