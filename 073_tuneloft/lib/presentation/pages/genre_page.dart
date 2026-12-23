import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../music_context.dart';
import '../widgets/covers.dart';
import '../widgets/tracklist_scaffold.dart';

/// Every song of one genre, calm to loud.
class GenrePage extends StatelessWidget {
  const GenrePage({super.key, required this.genre});

  final String genre;

  @override
  Widget build(BuildContext context) {
    final tracks = context.all<Track>().where((t) => t.genre == genre).toList()
      ..sort((a, b) => a.energy.compareTo(b.energy));
    if (tracks.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(genre)),
        body: const EmptyState(
          icon: Icons.music_off_rounded,
          title: 'No songs yet',
        ),
      );
    }
    return TracklistScaffold(
      title: genre,
      subtitle: 'From calm to loud',
      tracks: tracks,
      tint: Color(tracks.first.colorValue),
      art: CoverMosaic(tracks),
    );
  }
}
