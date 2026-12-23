import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../cubits/preferences_cubit.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/mini_player.dart';
import '../widgets/track_widgets.dart';
import 'album_page.dart';
import 'artist_page.dart';
import 'genre_page.dart';
import 'playlist_page.dart';

enum _Kind { all, songs, artists, albums, playlists }

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  String _query = '';
  _Kind _kind = _Kind.all;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _searchFor(String text) {
    _controller.text = text;
    setState(() => _query = text);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Search')),
    bottomNavigationBar: const MiniPlayer(),
    body: CollectionView<Track>(
      builder: (context, tracks) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          Focus(
            onFocusChange: (hasFocus) {
              if (!hasFocus) {
                context.read<PreferencesCubit>().rememberSearch(_query);
              }
            },
            child: SearchField(
              controller: _controller,
              hint: 'Songs, artists, albums or lyrics',
              onChanged: (q) => setState(() => _query = q),
            ),
          ),
          if (_query.trim().isEmpty)
            _Browse(tracks: tracks, onSearch: _searchFor)
          else ...[
            const SizedBox(height: Gap.md),
            ChoiceChips<_Kind>(
              values: _Kind.values,
              selected: _kind,
              labelOf: (k) =>
                  '${k.name[0].toUpperCase()}${k.name.substring(1)}',
              onSelected: (k) => setState(() => _kind = k),
            ),
            _Results(
              tracks: tracks,
              query: _query,
              kind: _kind,
              onShowAll: () => setState(() => _kind = _Kind.all),
            ),
          ],
        ],
      ),
    ),
  );
}

class _Results extends StatelessWidget {
  const _Results({
    required this.tracks,
    required this.query,
    required this.kind,
    required this.onShowAll,
  });

  final List<Track> tracks;
  final String query;
  final _Kind kind;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    bool shows(_Kind k) => kind == _Kind.all || kind == k;
    bool hit(String s) => s.toLowerCase().contains(q);
    final songs = shows(_Kind.songs)
        ? tracks.where((t) => t.matches(q)).toList()
        : const <Track>[];
    final sung = shows(_Kind.songs) && q.length > 2
        ? [
            for (final t in tracks)
              if (!t.matches(q))
                if (t.lyrics.where((l) => hit(l.text)).firstOrNull
                    case final line?)
                  (t, line.text),
          ]
        : const <(Track, String)>[];
    final artists = shows(_Kind.artists)
        ? context.all<Artist>().where((a) => hit(a.name) || hit(a.genre))
        : const <Artist>[];
    final albums = shows(_Kind.albums)
        ? context.all<Album>().where((a) => hit(a.title) || hit(a.artist))
        : const <Album>[];
    final playlists = shows(_Kind.playlists)
        ? context.all<Playlist>().where((p) => hit(p.name))
        : const <Playlist>[];
    if (songs.isEmpty &&
        sung.isEmpty &&
        artists.isEmpty &&
        albums.isEmpty &&
        playlists.isEmpty) {
      return EmptyState(
        icon: Icons.music_off_rounded,
        title: 'Nothing found',
        message: kind == _Kind.all
            ? 'Try a shorter word, or a line you remember.'
            : 'Nothing among ${kind.name}.',
        actionLabel: kind == _Kind.all ? null : 'Search everything',
        onAction: onShowAll,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (artists.isNotEmpty) const SectionHeader('Artists'),
        for (final artist in artists) ArtistTile(artist),
        if (songs.isNotEmpty) const SectionHeader('Songs'),
        for (var i = 0; i < songs.length; i++)
          TrackTile(tracks: songs, index: i, source: 'Search'),
        if (sung.isNotEmpty) const SectionHeader('In the lyrics'),
        for (final (track, line) in sung)
          TrackTile(
            tracks: [track],
            index: 0,
            source: 'Search',
            subtitle: '"$line"',
          ),
        if (albums.isNotEmpty) const SectionHeader('Albums'),
        for (final album in albums)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox.square(
              dimension: 52,
              child: Sleeve(motif: album.motif, colorValue: album.colorValue),
            ),
            title: Text(album.title),
            subtitle: Text('${album.artist} · ${album.releasedAt.year}'),
            onTap: () => context.push<void>(AlbumPage(albumId: album.id)),
          ),
        if (playlists.isNotEmpty) const SectionHeader('Your playlists'),
        for (final playlist in playlists)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: SizedBox.square(
              dimension: 52,
              child: CoverMosaic(playlist.resolve(tracks), radius: 6),
            ),
            title: Text(playlist.name),
            onTap: () =>
                context.push<void>(PlaylistPage(playlistId: playlist.id)),
          ),
      ],
    );
  }
}

class _Browse extends StatelessWidget {
  const _Browse({required this.tracks, required this.onSearch});

  final List<Track> tracks;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    final genres = {for (final t in tracks.reversed) t.genre: t};
    final recent = context.prefs.recentSearches;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (recent.isNotEmpty) ...[
          const SectionHeader('Recent'),
          Wrap(
            spacing: Gap.sm,
            children: [
              for (final text in recent)
                ActionChip(label: Text(text), onPressed: () => onSearch(text)),
            ],
          ),
        ],
        const SectionHeader('Browse by sound'),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisExtent: 104,
            mainAxisSpacing: Gap.md,
            crossAxisSpacing: Gap.md,
          ),
          children: [
            for (final MapEntry(key: genre, value: track) in genres.entries)
              _GenreCard(genre: genre, track: track),
          ],
        ),
        const SectionHeader('Artists on TuneLoft'),
        for (final artist in context.all<Artist>()) ArtistTile(artist),
      ],
    );
  }
}

class _GenreCard extends StatelessWidget {
  const _GenreCard({required this.genre, required this.track});

  final String genre;
  final Track track;

  @override
  Widget build(BuildContext context) => Material(
    clipBehavior: Clip.antiAlias,
    borderRadius: BorderRadius.circular(10),
    color: HSLColor.fromColor(
      Color(track.colorValue),
    ).withLightness(.38).toColor(),
    child: InkWell(
      onTap: () => context.push<void>(GenrePage(genre: genre)),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            bottom: -14,
            width: 78,
            height: 78,
            child: Transform.rotate(angle: .35, child: Cover(track)),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              genre,
              style: context.text.titleMedium?.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    ),
  );
}
