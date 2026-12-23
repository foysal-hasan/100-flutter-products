import 'package:podwave/core/core.dart';

import '../../domain/podcast.dart';
import '../cubits/player_cubit.dart';
import '../listener_context.dart';

/// Chapters of an episode; tapping one plays from there.
class ChapterList extends StatelessWidget {
  const ChapterList(this.episode, {super.key});

  final Episode episode;

  @override
  Widget build(BuildContext context) {
    final playing = context.select<PlayerCubit, int>(
      (c) => c.state.current?.id == episode.id
          ? episode.chapterAt(c.state.position)
          : -1,
    );
    return Column(
      children: [
        for (final (i, chapter) in episode.chapters.indexed)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.player.play(episode, from: chapter.start),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    child: i == playing
                        ? Icon(
                            Icons.graphic_eq_rounded,
                            size: 20,
                            color: context.colors.primary,
                          )
                        : Text(
                            '${i + 1}',
                            style: context.text.titleSmall?.copyWith(
                              color: context.colors.onSurfaceVariant,
                            ),
                          ),
                  ),
                  Expanded(
                    child: Text(
                      chapter.title,
                      style: context.text.titleSmall?.copyWith(
                        color: i == playing ? context.colors.primary : null,
                      ),
                    ),
                  ),
                  Text(Fmt.clock(chapter.start), style: context.text.bodySmall),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
