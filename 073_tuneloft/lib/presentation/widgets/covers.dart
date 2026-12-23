import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import 'sleeve_painter.dart';

class Sleeve extends StatelessWidget {
  const Sleeve({
    super.key,
    required this.motif,
    required this.colorValue,
    this.radius = 6,
  });

  final String motif;
  final int colorValue;
  final double radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: CustomPaint(
      painter: SleevePainter(motif: motif, color: Color(colorValue)),
      child: const SizedBox.expand(),
    ),
  );
}

class Cover extends StatelessWidget {
  const Cover(this.track, {super.key, this.radius = 6});

  final Track track;
  final double radius;

  @override
  Widget build(BuildContext context) =>
      Sleeve(motif: track.motif, colorValue: track.colorValue, radius: radius);
}

/// Up to four different sleeves, for playlists and mixes.
class CoverMosaic extends StatelessWidget {
  const CoverMosaic(this.tracks, {super.key, this.radius = 8});

  final List<Track> tracks;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final covers = {
      for (final t in tracks) t.albumId: t,
    }.values.take(4).toList();
    if (covers.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: context.colors.outlineVariant,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: const Center(child: Icon(Icons.music_note_rounded)),
      );
    }
    if (covers.length < 4) return Cover(covers.first, radius: radius);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Column(
        children: [
          for (final row in [covers.take(2), covers.skip(2)])
            Expanded(
              child: Row(
                children: [
                  for (final track in row)
                    Expanded(child: Cover(track, radius: 0)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Round artist portrait: initials over concentric rings in their colour.
class ArtistPortrait extends StatelessWidget {
  const ArtistPortrait(this.artist, {super.key, this.size = 56});

  final Artist artist;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: SleevePainter(
              motif: 'waves',
              color: Color(artist.colorValue),
            ),
          ),
          Center(
            child: Text(
              artist.name
                  .split(' ')
                  .where((w) => w.length > 1)
                  .take(2)
                  .map((w) => w[0].toUpperCase())
                  .join(),
              style: context.text.titleLarge?.copyWith(
                fontSize: size * .34,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
