import 'package:radiogarden/core/core.dart';

import '../cubits/air_actions.dart';
import '../widgets/song_tile.dart';

class SongsPage extends StatefulWidget {
  const SongsPage({super.key});

  @override
  State<SongsPage> createState() => _SongsPageState();
}

class _SongsPageState extends State<SongsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final air = context.watchAir();
    final needle = _query.trim().toLowerCase();
    final shown =
        air.songs
            .where(
              (s) => '${s.track.title} ${s.track.artist}'
                  .toLowerCase()
                  .contains(needle),
            )
            .toList()
          ..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return Scaffold(
      appBar: AppBar(title: const Text('Saved songs')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          SearchField(
            hint: 'Title or artist',
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          if (shown.isEmpty)
            EmptyState(
              icon: Icons.favorite_border_rounded,
              title: needle.isEmpty ? 'No songs saved' : 'No match',
              message: needle.isEmpty
                  ? 'Tap the heart next to a song while you listen.'
                  : 'Try part of the title or artist.',
            ),
          for (final song in shown)
            if (air.station(song.stationId) case final station?)
              SongTile(
                track: song.track,
                station: station,
                isSaved: true,
                detail: '${station.name}, ${Fmt.dayMonth(song.savedAt)}',
              ),
        ],
      ),
    );
  }
}
