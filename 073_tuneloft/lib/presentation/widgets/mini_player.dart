import 'package:tuneloft/core/core.dart';

import '../../domain/playback.dart';
import '../cubits/player_cubit.dart';
import '../music_context.dart';
import '../pages/now_playing_page.dart';
import 'covers.dart';

/// Current song above the navigation bar; hidden when the queue is empty.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<PlayerCubit, Playback>(
    builder: (context, state) {
      final track = state.current;
      if (track == null) return const SizedBox.shrink();
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          child: Material(
            key: const ValueKey('mini_player'),
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.circular(10),
            color: HSLColor.fromColor(
              Color(track.colorValue),
            ).withLightness(.24).toColor(),
            child: InkWell(
              onTap: () => context.push<void>(const NowPlayingPage()),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        SizedBox.square(dimension: 42, child: Cover(track)),
                        const SizedBox(width: Gap.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                track.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.titleSmall?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                track.artist,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.bodySmall?.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: state.isPlaying ? 'Pause' : 'Resume',
                          color: Colors.white,
                          onPressed: context.player.toggle,
                          icon: Icon(
                            state.isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next',
                          color: Colors.white,
                          onPressed: context.player.next,
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                      ],
                    ),
                  ),
                  LinearProgressIndicator(
                    value: state.progress,
                    minHeight: 2,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
