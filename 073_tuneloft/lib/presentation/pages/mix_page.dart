import 'package:tuneloft/core/core.dart';

import '../../domain/recommendations.dart';
import '../widgets/covers.dart';
import '../widgets/playlist_form.dart';
import '../widgets/tracklist_scaffold.dart';

/// A generated mix, which can be kept as a playlist.
class MixPage extends StatelessWidget {
  const MixPage({super.key, required this.mix});

  final Mix mix;

  @override
  Widget build(BuildContext context) => TracklistScaffold(
    title: mix.title,
    subtitle: 'Your favourites, then songs you have not played yet',
    tracks: mix.tracks,
    tint: Color(mix.tracks.first.colorValue),
    art: CoverMosaic(mix.tracks),
    actions: [
      IconButton(
        tooltip: 'Save as playlist',
        onPressed: () => context.sheet<void>(
          (_) => PlaylistForm(
            suggestedName: mix.title,
            initialTrackIds: [for (final t in mix.tracks) t.id],
          ),
        ),
        icon: const Icon(Icons.library_add_outlined),
      ),
    ],
  );
}
