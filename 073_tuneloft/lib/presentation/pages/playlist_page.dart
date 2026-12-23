import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../../domain/recommendations.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_form.dart';
import '../widgets/track_widgets.dart';
import 'song_picker_page.dart';

class PlaylistPage extends StatefulWidget {
  const PlaylistPage({super.key, required this.playlistId});

  final String playlistId;

  @override
  State<PlaylistPage> createState() => _PlaylistPageState();
}

class _PlaylistPageState extends State<PlaylistPage> {
  TrackSort _sort = TrackSort.custom;

  void _delete(Playlist playlist) {
    final cubit = context.store<Playlist>()..remove(playlist.id);
    context
      ..pop<void>()
      ..undoable('"${playlist.name}" deleted', () => cubit.add(playlist));
  }

  void _remove(Playlist playlist, Track track) {
    final cubit = context.store<Playlist>()..update(playlist.toggled(track.id));
    context.undoable('"${track.title}" removed', () => cubit.update(playlist));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Playlist>>();
    final playlist = cubit.byId(widget.playlistId);
    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          icon: Icons.library_music_outlined,
          title: 'This playlist was deleted',
        ),
      );
    }
    final library = context.all<Track>();
    final tracks = _sort.apply(playlist.resolve(library));
    void addSongs() =>
        context.push<void>(SongPickerPage(playlistId: playlist.id));
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Add songs',
            onPressed: addSongs,
            icon: const Icon(Icons.playlist_add_rounded),
          ),
          IconButton(
            tooltip: 'Edit playlist',
            onPressed: () =>
                context.sheet<void>((_) => PlaylistForm(playlist: playlist)),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete playlist',
            onPressed: () => _delete(playlist),
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      bottomNavigationBar: const MiniPlayer(),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        buildDefaultDragHandles: false,
        header: _Header(
          playlist: playlist,
          tracks: tracks,
          sort: _sort,
          onSort: (s) => setState(() => _sort = s),
        ),
        footer: tracks.isEmpty
            ? EmptyState(
                icon: Icons.playlist_add_rounded,
                title: 'No songs yet',
                message: 'Find the first song and we will suggest the rest.',
                actionLabel: 'Add songs',
                onAction: addSongs,
              )
            : _Suggestions(playlist: playlist, tracks: tracks),
        itemCount: tracks.length,
        onReorderItem: (from, to) => cubit.update(playlist.moved(from, to)),
        itemBuilder: (context, i) => Dismissible(
          key: ValueKey(tracks[i].id),
          direction: DismissDirection.endToStart,
          onDismissed: (_) => _remove(playlist, tracks[i]),
          child: TrackTile(
            tracks: tracks,
            index: i,
            source: playlist.name,
            trailing: _sort == TrackSort.custom
                ? ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(Gap.md),
                      child: Icon(Icons.drag_handle_rounded),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.playlist,
    required this.tracks,
    required this.sort,
    required this.onSort,
  });

  final Playlist playlist;
  final List<Track> tracks;
  final TrackSort sort;
  final ValueChanged<TrackSort> onSort;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          SizedBox.square(dimension: 124, child: CoverMosaic(tracks)),
          const SizedBox(width: Gap.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(playlist.name, style: context.text.headlineSmall),
                if (playlist.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(playlist.description),
                ],
                const SizedBox(height: 4),
                Text(
                  songCount(tracks),
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      const SizedBox(height: Gap.lg),
      PlayButtons(tracks, source: playlist.name),
      if (tracks.length > 1) ...[
        const SizedBox(height: Gap.md),
        ChoiceChips<TrackSort>(
          values: TrackSort.values,
          selected: sort,
          labelOf: (s) => s.label,
          onSelected: onSort,
        ),
      ],
      const SizedBox(height: Gap.sm),
    ],
  );
}

/// Songs that fit the playlist, each one tap away from joining it.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.playlist, required this.tracks});

  final Playlist playlist;
  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    final songs = similarTo(
      tracks,
      context.all<Track>(),
      count: 4,
      perArtist: 2,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader('Would fit right in'),
        for (var i = 0; i < songs.length; i++)
          TrackTile(
            tracks: songs,
            index: i,
            source: 'Suggestions',
            trailing: IconButton(
              tooltip: 'Add ${songs[i].title}',
              onPressed: () => context.store<Playlist>().update(
                playlist.withAll([songs[i].id]),
              ),
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ),
      ],
    );
  }
}
