import 'package:tuneloft/core/core.dart';

import '../../domain/music.dart';
import '../pages/lyrics_page.dart';

/// Current and following line; opens the full lyrics.
class LyricsCard extends StatelessWidget {
  const LyricsCard({super.key, required this.track, required this.position});

  final Track track;
  final Duration position;

  @override
  Widget build(BuildContext context) {
    final i = track.lyricAt(position);
    final lines = track.lyrics.skip(i < 0 ? 0 : i).take(3).toList();
    return Padding(
      padding: const EdgeInsets.only(top: Gap.lg),
      child: Material(
        color: HSLColor.fromColor(
          Color(track.colorValue),
        ).withLightness(.32).toColor(),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push<void>(const LyricsPage()),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Lyrics',
                        style: context.text.labelLarge?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.open_in_full_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: Gap.md),
                for (final (n, line) in lines.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      line.text,
                      style: context.text.titleLarge?.copyWith(
                        fontSize: 19,
                        color: n == 0 && i >= 0 ? Colors.white : Colors.white60,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
