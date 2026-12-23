import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../music_context.dart';
import '../widgets/tracklist_scaffold.dart';

class LikedArt extends StatelessWidget {
  const LikedArt({super.key});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1DB954), Color(0xFF0B4F2A)],
      ),
    ),
    child: const FractionallySizedBox(
      widthFactor: .44,
      heightFactor: .44,
      child: FittedBox(
        child: Icon(Icons.favorite_rounded, color: Colors.white),
      ),
    ),
  );
}

class LikedPage extends StatelessWidget {
  const LikedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final liked = context.all<Track>().where((t) => t.isLiked).toList();
    if (liked.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Liked songs')),
        body: const EmptyState(
          icon: Icons.favorite_outline_rounded,
          title: 'No liked songs',
          message: 'Tap the heart on a song to keep it here.',
        ),
      );
    }
    return TracklistScaffold(
      title: 'Liked songs',
      tracks: liked,
      tint: const Color(0xFF1DB954),
      art: const LikedArt(),
    );
  }
}
