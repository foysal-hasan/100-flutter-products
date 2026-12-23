import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_form.dart';
import '../widgets/track_widgets.dart';
import 'album_page.dart';
import 'artist_page.dart';
import 'liked_page.dart';
import 'playlist_page.dart';

enum _Shelf { playlists, albums, artists }

class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key});

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  _Shelf _shelf = _Shelf.playlists;
  bool _isAlphabetical = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Your library'),
      actions: [
        IconButton(
          tooltip: _isAlphabetical ? 'Sort by recent' : 'Sort A to Z',
          onPressed: () => setState(() => _isAlphabetical = !_isAlphabetical),
          icon: Icon(
            _isAlphabetical
                ? Icons.schedule_rounded
                : Icons.sort_by_alpha_rounded,
          ),
        ),
        IconButton(
          tooltip: 'New playlist',
          onPressed: () => context.sheet<void>((_) => const PlaylistForm()),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    bottomNavigationBar: const MiniPlayer(),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        ChoiceChips<_Shelf>(
          values: _Shelf.values,
          selected: _shelf,
          labelOf: (s) => switch (s) {
            _Shelf.playlists => 'Playlists',
            _Shelf.albums => 'Albums',
            _Shelf.artists => 'Artists',
          },
          onSelected: (s) => setState(() => _shelf = s),
        ),
        const SizedBox(height: Gap.md),
        switch (_shelf) {
          _Shelf.playlists => _Playlists(isAlphabetical: _isAlphabetical),
          _Shelf.albums => _Albums(isAlphabetical: _isAlphabetical),
          _Shelf.artists => _Artists(isAlphabetical: _isAlphabetical),
        },
      ],
    ),
  );
}

class _Playlists extends StatelessWidget {
  const _Playlists({required this.isAlphabetical});

  final bool isAlphabetical;

  @override
  Widget build(BuildContext context) {
    final tracks = context.all<Track>();
    final liked = tracks.where((t) => t.isLiked).toList();
    final playlists = [...context.all<Playlist>()];
    if (isAlphabetical) {
      playlists.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return Column(
      children: [
        _Row(
          art: const LikedArt(),
          title: 'Liked songs',
          subtitle: songCount(liked),
          onTap: () => context.push<void>(const LikedPage()),
        ),
        for (final playlist in playlists)
          _Row(
            art: CoverMosaic(playlist.resolve(tracks)),
            title: playlist.name,
            subtitle: songCount(playlist.resolve(tracks)),
            onTap: () =>
                context.push<void>(PlaylistPage(playlistId: playlist.id)),
          ),
        const SizedBox(height: Gap.md),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => context.sheet<void>((_) => const PlaylistForm()),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New playlist'),
          ),
        ),
      ],
    );
  }
}

class _Albums extends StatelessWidget {
  const _Albums({required this.isAlphabetical});

  final bool isAlphabetical;

  @override
  Widget build(BuildContext context) {
    final albums = context.all<Album>().where((a) => a.isSaved).toList()
      ..sort(
        (a, b) => isAlphabetical
            ? a.title.compareTo(b.title)
            : b.releasedAt.compareTo(a.releasedAt),
      );
    if (albums.isEmpty) {
      return EmptyState(
        icon: Icons.album_outlined,
        title: 'No saved albums',
        message: 'Save an album from its page to keep it here.',
        actionLabel: 'Find albums',
        onAction: () => AppShell.goTo(context, 1),
      );
    }
    return GridView(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: .77,
        mainAxisSpacing: Gap.lg,
        crossAxisSpacing: Gap.lg,
      ),
      children: [
        for (final album in albums)
          SleeveCard(
            art: Sleeve(motif: album.motif, colorValue: album.colorValue),
            title: album.title,
            subtitle: album.artist,
            onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
          ),
      ],
    );
  }
}

class _Artists extends StatelessWidget {
  const _Artists({required this.isAlphabetical});

  final bool isAlphabetical;

  @override
  Widget build(BuildContext context) {
    final artists = context.all<Artist>().where((a) => a.isFollowed).toList();
    if (isAlphabetical) artists.sort((a, b) => a.name.compareTo(b.name));
    if (artists.isEmpty) {
      return EmptyState(
        icon: Icons.person_add_alt_rounded,
        title: 'You follow nobody yet',
        message: 'Follow artists to hear about new releases.',
        actionLabel: 'Find artists',
        onAction: () => AppShell.goTo(context, 1),
      );
    }
    return Column(children: [for (final a in artists) ArtistTile(a)]);
  }
}

class _Row extends StatelessWidget {
  const _Row({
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
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.sm),
      child: Row(
        children: [
          SizedBox.square(dimension: 66, child: art),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleMedium,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: context.text.bodyMedium?.copyWith(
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
  );
}
