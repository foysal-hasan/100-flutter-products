import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../../domain/playlist.dart';
import '../music_context.dart';
import '../widgets/covers.dart';

/// Adds and removes songs of a playlist, with search.
class SongPickerPage extends StatefulWidget {
  const SongPickerPage({super.key, required this.playlistId});

  final String playlistId;

  @override
  State<SongPickerPage> createState() => _SongPickerPageState();
}

class _SongPickerPageState extends State<SongPickerPage> {
  String _query = '';
  bool _likedOnly = false;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<CollectionCubit<Playlist>>();
    final playlist = cubit.byId(widget.playlistId);
    final songs = context
        .all<Track>()
        .where((t) => t.matches(_query) && (!_likedOnly || t.isLiked))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add songs'),
        actions: [
          TextButton(
            onPressed: () => context.pop<void>(),
            child: Text('Done (${playlist?.trackIds.length ?? 0})'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          SearchField(
            hint: 'Find a song',
            onChanged: (q) => setState(() => _query = q),
          ),
          const SizedBox(height: Gap.md),
          ChoiceChips<bool>(
            values: const [false, true],
            selected: _likedOnly,
            labelOf: (liked) => liked ? 'Liked songs' : 'All songs',
            onSelected: (v) => setState(() => _likedOnly = v),
          ),
          const SizedBox(height: Gap.sm),
          if (songs.isEmpty)
            const EmptyState(
              icon: Icons.music_off_rounded,
              title: 'No song matches',
            ),
          if (playlist != null)
            for (final track in songs)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                secondary: SizedBox.square(dimension: 46, child: Cover(track)),
                title: Text(track.title),
                subtitle: Text(track.artist),
                value: playlist.trackIds.contains(track.id),
                onChanged: (_) => cubit.update(playlist.toggled(track.id)),
              ),
        ],
      ),
    );
  }
}
